import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class NotificationProvider extends ChangeNotifier {
  bool isLoading = true;
  List<Map<String, dynamic>> todayNotifications = [];
  List<Map<String, dynamic>> pastNotifications = [];

  Future<void> fetchNotifications() async {
    isLoading = true;
    notifyListeners();

    try {
      final supabase = Supabase.instance.client;
      final myId = supabase.auth.currentUser!.id;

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

      final response = await supabase
          .from('notifications')
          .select()
          .eq('room_id', roomId)
          .eq('user_id', myId)
          .order('created_at', ascending: false);

      List<Map<String, dynamic>> todayList = [];
      List<Map<String, dynamic>> pastList = [];

      final now = DateTime.now();
      final formatter = DateFormat('yyyy-MM-dd');
      final todayStr = formatter.format(now);

      for (var item in response) {
        String createdAtStr = item['created_at'];
        String dateOnly = createdAtStr.substring(0, 10);

        if (dateOnly == todayStr) {
          todayList.add(item);
        } else {
          pastList.add(item);
        }
      }

      todayNotifications = todayList;
      pastNotifications = pastList;
    } catch (e) {
      debugPrint("Error fetching persistent notifications: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  static Future<void> createNotification({
    required String roomId,
    required String targetUserId,
    required String title,
    required String description,
    required String type,
    required String time,
  }) async {
    try {
      final supabase = Supabase.instance.client;

      await supabase.from('notifications').insert({
        'room_id': roomId,
        'user_id': targetUserId,
        'title': title,
        'description': description,
        'type': type,
        'time': time,
      });
    } catch (e) {
      debugPrint("Error creating notification: $e");
    }
  }
}
