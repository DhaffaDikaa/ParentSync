import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ActivityProvider extends ChangeNotifier {
  bool isLoading = true;
  List<Map<String, dynamic>> allTodayTasks = [];
  List<Map<String, dynamic>> displayTasks = [];

  int totalTasks = 0;
  int doneTasks = 0;
  int currentFilter = 0; 

  Map<String, String> userNames = {}; 

  ActivityProvider() {
    fetchActivities();
  }

  Future<void> fetchActivities() async {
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
      final creatorId = room['creator_id'];
      final partnerId = room['partner_id'];

      List<String> userIds = [];
      if (creatorId != null) userIds.add(creatorId);
      if (partnerId != null) userIds.add(partnerId);

      for (String id in userIds) {
        final profile = await supabase
            .from('profiles')
            .select('id, full_name, username')
            .eq('id', id)
            .maybeSingle();
        if (profile != null) {

          String fullName =
              profile['full_name'] ?? profile['username'] ?? 'Pengguna';
          userNames[id] = fullName.split(' ')[0];
        }
      }

      final tasks = await supabase
          .from('tasks')
          .select()
          .eq('room_id', roomId)
          .order('schedule_time', ascending: true);

      final currentWeekday = DateTime.now().weekday.toString();

      allTodayTasks = [];
      totalTasks = 0;
      doneTasks = 0;

      for (var task in tasks) {
        String activeDays = task['active_days'] ?? '';
        if (activeDays.split(',').contains(currentWeekday)) {
          allTodayTasks.add(task);
          totalTasks++;
          if (task['is_done'] == true) {
            doneTasks++;
          }
        }
      }

      applyFilter(currentFilter);
    } catch (e) {
      debugPrint("Error fetching activities: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void applyFilter(int filterIndex) {
    currentFilter = filterIndex;
    if (filterIndex == 0) {
      displayTasks = List.from(allTodayTasks); 
    } else if (filterIndex == 1) {
      displayTasks = allTodayTasks
          .where((t) => t['is_done'] != true)
          .toList(); 
    } else if (filterIndex == 2) {
      displayTasks = allTodayTasks
          .where((t) => t['is_done'] == true)
          .toList(); 
    }
    notifyListeners();
  }
}
