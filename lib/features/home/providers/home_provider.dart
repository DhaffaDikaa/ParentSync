import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../profile/providers/notification_provider.dart';

class HomeProvider extends ChangeNotifier {
  bool isLoading = true;
  bool isUploading = false;
  String myName = "";
  String roomName = "";
  String? partnerName;
  String myId = "";
  String? partnerId;
  String? _roomId;

  int myDoneTasks = 0;
  int myTotalTasks = 0;
  int partnerDoneTasks = 0;
  int partnerTotalTasks = 0;

  Map<String, dynamic>? urgentTask;
  List<dynamic> todayTasks = [];

  HomeProvider() {
    _initializeFirebaseMessaging();
  }

  void _initializeFirebaseMessaging() {
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        await Supabase.instance.client
            .from('profiles')
            .update({'fcm_token': newToken})
            .eq('id', userId);
      }
    });
  }

  Future<void> loadHomeData() async {
    isLoading = true;
    notifyListeners();

    try {
      final supabase = Supabase.instance.client;
      myId = supabase.auth.currentUser!.id;

      try {
        final fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null) {
          await supabase
              .from('profiles')
              .update({'fcm_token': fcmToken})
              .eq('id', myId);
        }
      } catch (_) {}

      final room = await supabase
          .from('rooms')
          .select()
          .or('creator_id.eq.$myId,partner_id.eq.$myId')
          .limit(1)
          .maybeSingle();

      if (room == null) {
        isLoading = false;
        notifyListeners();
        return;
      }

      roomName = room['room_name'];
      _roomId = room['id'];
      final creatorId = room['creator_id'];
      final pId = room['partner_id'];

      partnerId = (myId == creatorId) ? pId : creatorId;

      final myProfile = await supabase
          .from('profiles')
          .select('full_name, username')
          .eq('id', myId)
          .maybeSingle();
      myName = myProfile?['full_name'] ?? myProfile?['username'] ?? 'Pengguna';

      if (partnerId != null) {
        final partnerProfile = await supabase
            .from('profiles')
            .select('full_name, username')
            .eq('id', partnerId!)
            .maybeSingle();
        partnerName =
            partnerProfile?['full_name'] ?? partnerProfile?['username'];
      } else {
        partnerName = null;
      }

      final tasks = await supabase
          .from('tasks')
          .select()
          .eq('room_id', _roomId!)
          .order('schedule_time', ascending: true);

      myDoneTasks = 0;
      myTotalTasks = 0;
      partnerDoneTasks = 0;
      partnerTotalTasks = 0;
      urgentTask = null;

      List<dynamic> filteredTodayTasks = [];
      final currentWeekday = DateTime.now().weekday;

      for (var task in tasks) {
        String activeDaysStr = task['active_days'] ?? '';
        List<String> days = activeDaysStr.split(',');

        if (!days.contains(currentWeekday.toString())) {
          continue;
        }

        filteredTodayTasks.add(task);

        bool isDone = task['is_done'] ?? false;

        if (task['assigned_to'] == myId) {
          myTotalTasks++;
          if (isDone) myDoneTasks++;
        } else if (task['assigned_to'] == partnerId && partnerId != null) {
          partnerTotalTasks++;
          if (isDone) partnerDoneTasks++;
        }

        if (task['priority'] == 'Urgent' && urgentTask == null && !isDone) {
          urgentTask = task;
        }
      }

      todayTasks = filteredTodayTasks;
    } catch (e) {
      debugPrint("Error HomeData: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String get _nowHHmm {
    final now = DateTime.now();
    return "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
  }

  Future<bool> sendReminder(String taskTitle) async {
    if (partnerId == null || _roomId == null) return false;

    isUploading = true;
    notifyListeners();

    try {
      final supabase = Supabase.instance.client;

      final response = await supabase
          .from('profiles')
          .select('fcm_token')
          .eq('id', partnerId!)
          .maybeSingle();

      final hasToken = response != null && response['fcm_token'] != null;
      if (!hasToken) {
        debugPrint("Partner belum punya fcm_token terdaftar.");
      }

      await NotificationProvider.createNotification(
        roomId: _roomId!,
        targetUserId: partnerId!,
        title: 'Pengingat Tugas',
        description: '$myName mengingatkanmu untuk: $taskTitle',
        type: 'reminder',
        time: _nowHHmm,
      );

      return true;
    } catch (e) {
      debugPrint("Error send reminder: $e");
      return false;
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }

  Future<bool> completeTaskWithProof(
    String taskId,
    Uint8List imageBytes,
    String fileName,
  ) async {
    isUploading = true;
    notifyListeners();

    try {
      final supabase = Supabase.instance.client;

      final uniqueFileName =
          '${DateTime.now().millisecondsSinceEpoch}_$taskId.jpg';

      await supabase.storage
          .from('task_proofs')
          .uploadBinary(uniqueFileName, imageBytes);

      final photoUrl = supabase.storage
          .from('task_proofs')
          .getPublicUrl(uniqueFileName);

      await supabase
          .from('tasks')
          .update({'is_done': true, 'photo_url': photoUrl})
          .eq('id', taskId);

      if (partnerId != null && _roomId != null) {
        await NotificationProvider.createNotification(
          roomId: _roomId!,
          targetUserId: partnerId!,
          title: 'Tugas Selesai',
          description: '$myName sudah menyelesaikan sebuah tugas.',
          type: 'done',
          time: _nowHHmm,
        );
      }

      await loadHomeData();
      return true;
    } catch (e) {
      debugPrint("Error upload proof: $e");
      return false;
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }

  Future<void> undoTask(String taskId) async {
    isUploading = true;
    notifyListeners();
    try {
      await Supabase.instance.client
          .from('tasks')
          .update({'is_done': false, 'photo_url': null})
          .eq('id', taskId);
      await loadHomeData();
    } catch (e) {
      debugPrint("Error undo task: $e");
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }
}
