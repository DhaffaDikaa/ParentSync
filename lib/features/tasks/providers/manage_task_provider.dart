import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/services/notification_service.dart';

class ManageTaskProvider extends ChangeNotifier {
  bool isLoading = false;
  List<Map<String, dynamic>> tasksList = [];
  Map<String, String> userNames = {};
  String myId = '';
  String partnerId = '';
  String myName = 'Saya';
  String partnerName = 'Pasangan';

  Future<void> fetchAllTasks() async {
    isLoading = true;
    notifyListeners();

    try {
      final supabase = Supabase.instance.client;
      myId = supabase.auth.currentUser!.id;

      final room = await supabase
          .from('rooms')
          .select()
          .or('creator_id.eq.$myId,partner_id.eq.$myId')
          .maybeSingle();

      if (room == null) {
        isLoading = false;
        notifyListeners();
        return;
      }

      final roomId = room['id'];
      final creatorId = room['creator_id'];
      final pId = room['partner_id'];

      partnerId = (creatorId == myId) ? (pId ?? '') : creatorId;

      final profiles = await supabase
          .from('profiles')
          .select('id, full_name, username');
      for (var p in profiles) {
        String name = p['full_name'] ?? p['username'] ?? 'Anggota';
        userNames[p['id']] = name;
        if (p['id'] == myId) myName = name;
        if (p['id'] == partnerId) partnerName = name;
      }

      final response = await supabase
          .from('tasks')
          .select()
          .eq('room_id', roomId)
          .order('schedule_time', ascending: true);

      tasksList = List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint("Error fetching tasks: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateTask({
    required String taskId,
    required String title,
    required String scheduleTime,
    required String activeDays,
    required String assignedTo,
    required String priority,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final supabase = Supabase.instance.client;

      await supabase
          .from('tasks')
          .update({
            'title': title,
            'schedule_time': scheduleTime,
            'active_days': activeDays,

            'assigned_to': assignedTo.isEmpty ? null : assignedTo,
            'priority': priority,
          })
          .eq('id', taskId);

      final timeParts = scheduleTime.split(':');
      final activeDaysInt = activeDays
          .split(',')
          .where((d) => d.trim().isNotEmpty)
          .map((d) => int.parse(d.trim()))
          .toList();

      await NotificationService.scheduleTaskNotifications(
        taskId: taskId,
        taskTitle: title,
        priority: priority,
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
        activeDays: activeDaysInt,
      );

      await fetchAllTasks();
      return true;
    } catch (e) {
      debugPrint("Error updating task: $e");
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTask(String taskId) async {
    isLoading = true;
    notifyListeners();

    try {
      final supabase = Supabase.instance.client;
      await supabase.from('tasks').delete().eq('id', taskId);

      await NotificationService.cancelTaskNotifications(taskId);

      await fetchAllTasks();
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error deleting task: $e");
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
