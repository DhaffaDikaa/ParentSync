import 'package:supabase_flutter/supabase_flutter.dart';

class TaskRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String?> getCurrentUserRoomId() async {
    final userId = _supabase.auth.currentUser!.id;
    final response = await _supabase
        .from('rooms')
        .select('id')
        .or('creator_id.eq.$userId,partner_id.eq.$userId')
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    return response?['id'];
  }

  Future<void> addTask({
    required String roomId,
    required String title,
    required String scheduleTime,
    required String priority,
  }) async {
    await _supabase.from('tasks').insert({
      'room_id': roomId,
      'title': title,
      'schedule_time': scheduleTime,
      'priority': priority,
    });
  }

  Future<List<dynamic>> getRoomTasks(String roomId) async {
    return await _supabase
        .from('tasks')
        .select()
        .eq('room_id', roomId)
        .order('created_at', ascending: true);
  }
}
