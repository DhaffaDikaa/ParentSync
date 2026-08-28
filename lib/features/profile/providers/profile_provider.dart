import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileProvider extends ChangeNotifier {
  bool isLoading = false;
  Map<String, dynamic>? userProfile;
  int notStartedTasks = 0;
  int tasksDoneCount = 0;

  List<Map<String, dynamic>> familyMembers = [];
  List<Map<String, dynamic>> memberCompletedTasks = [];

  Future<void> fetchProfileData() async {
    isLoading = true;
    notifyListeners();
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser!.id;
      final email = supabase.auth.currentUser!.email;

      final response = await supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (response != null) {
        userProfile = response;
        userProfile!['email'] = email;
      }

      final tasksResponse = await supabase
          .from('tasks')
          .select('is_done')
          .eq('assigned_to', userId);
      int notStarted = 0;
      int done = 0;
      for (var task in tasksResponse) {
        if (task['is_done'] == true) {
          done++;
        } else {
          notStarted++;
        }
      }
      notStartedTasks = notStarted;
      tasksDoneCount = done;
    } catch (e) {
      debugPrint("Error fetching profile: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String role,
    required String phoneNumber,
  }) async {
    isLoading = true;
    notifyListeners();
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser!.id;
      await supabase
          .from('profiles')
          .update({
            'full_name': fullName,
            'role': role,
            'phone_number': phoneNumber,
          })
          .eq('id', userId);
      await fetchProfileData();
      return true;
    } catch (e) {
      debugPrint("Error updating profile: $e");
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> uploadAvatar(Uint8List imageBytes, String fileName) async {
    isLoading = true;
    notifyListeners();
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser!.id;
      final uniqueFileName =
          '${DateTime.now().millisecondsSinceEpoch}_$fileName';

      await supabase.storage
          .from('avatars')
          .uploadBinary(uniqueFileName, imageBytes);
      final avatarUrl = supabase.storage
          .from('avatars')
          .getPublicUrl(uniqueFileName);

      await supabase
          .from('profiles')
          .update({'avatar_url': avatarUrl})
          .eq('id', userId);
      await fetchProfileData();
      return true;
    } catch (e) {
      debugPrint("Error upload avatar: $e");
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFamilyMembers() async {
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
      if (room == null) return;

      List<String> memberIds = [];
      if (room['creator_id'] != null) memberIds.add(room['creator_id']);
      if (room['partner_id'] != null) memberIds.add(room['partner_id']);

      List<Map<String, dynamic>> tempMembers = [];
      final currentWeekday = DateTime.now().weekday.toString();

      for (String id in memberIds) {
        final profile = await supabase
            .from('profiles')
            .select()
            .eq('id', id)
            .maybeSingle();
        if (profile == null) continue;

        final tasks = await supabase
            .from('tasks')
            .select()
            .eq('room_id', room['id'])
            .eq('assigned_to', id);

        int totalToday = 0;
        int doneToday = 0;

        for (var task in tasks) {
          String activeDays = task['active_days'] ?? '';
          if (activeDays.split(',').contains(currentWeekday)) {
            totalToday++;
            if (task['is_done'] == true) doneToday++;
          }
        }

        tempMembers.add({
          'id': profile['id'],
          'name': profile['full_name'] ?? profile['username'] ?? 'Pengguna',
          'role': profile['role'] ?? 'Mom',
          'avatar_url': profile['avatar_url'],
          'total_tasks': totalToday,
          'done_tasks': doneToday,
        });
      }
      familyMembers = tempMembers;
    } catch (e) {
      debugPrint("Error fetch family: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMemberCompletedTasks(String memberId) async {
    isLoading = true;
    notifyListeners();
    try {
      final supabase = Supabase.instance.client;
      final currentWeekday = DateTime.now().weekday.toString();

      final tasks = await supabase
          .from('tasks')
          .select()
          .eq('assigned_to', memberId)
          .eq('is_done', true);

      memberCompletedTasks = tasks.where((task) {
        String activeDays = task['active_days'] ?? '';
        return activeDays.split(',').contains(currentWeekday);
      }).toList();
    } catch (e) {
      debugPrint("Error fetch completed tasks: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
