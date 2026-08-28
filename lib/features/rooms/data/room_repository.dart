import 'package:supabase_flutter/supabase_flutter.dart';

class RoomRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> createRoom({
    required String roomName,
    required String roomCode,
  }) async {
    final userId = _supabase.auth.currentUser!.id;

    await _supabase.from('rooms').insert({
      'room_name': roomName,
      'room_code': roomCode,
      'creator_id': userId,
    });
  }

  Future<void> joinRoom({required String roomCode}) async {
    final userId = _supabase.auth.currentUser!.id;

    final response = await _supabase
        .from('rooms')
        .select()
        .eq('room_code', roomCode)
        .maybeSingle();

    if (response == null) {
      throw Exception('Kode keluarga tidak ditemukan!');
    }

    final roomId = response['id'];
    final creatorId = response['creator_id'];
    final existingPartnerId = response['partner_id'];

    if (creatorId == userId) {
      throw Exception('Kamu tidak bisa bergabung ke room milikmu sendiri!');
    }

    if (existingPartnerId != null && existingPartnerId != userId) {
      throw Exception('Room ini sudah memiliki pasangan terhubung!');
    }

    await _supabase
        .from('rooms')
        .update({'partner_id': userId})
        .eq('room_code', roomCode);

    await _supabase
        .from('tasks')
        .update({'assigned_to': userId})
        .eq('room_id', roomId)
        .isFilter('assigned_to', null);
  }
}
