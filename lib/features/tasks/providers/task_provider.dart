
import 'package:flutter/material.dart';
import 'task_repository.dart';
import '../../../core/services/notification_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository _taskRepository = TaskRepository();

  bool _isLoading = false;
  String? _errorMessage;
  List<dynamic> _tasks = [];
  List<dynamic> _unassignedTasks = [];
  List<dynamic> _assignedTasks = [];
  String? _currentRoomId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<dynamic> get tasks => _tasks;
  List<dynamic> get unassignedTasks => _unassignedTasks;
  List<dynamic> get assignedTasks => _assignedTasks;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> loadTasks() async {
    _setLoading(true);
    try {
      _currentRoomId ??= await _taskRepository.getCurrentUserRoomId();
      if (_currentRoomId != null) {
        _tasks = await _taskRepository.getRoomTasks(_currentRoomId!);
      }
    } catch (e) {
      _errorMessage = "Gagal memuat kegiatan";
    } finally {
      _setLoading(false);
    }
  }
  Future<bool> saveTask({
    required String title,
    required String scheduleTime,
    required String priority,
    required bool isRepeat,
    required List<int> activeDays,
  }) async {
    if (title.isEmpty || scheduleTime.isEmpty) {
      _errorMessage = "Nama kegiatan dan waktu harus diisi";
      return false;
    }
    if (activeDays.isEmpty) {
      _errorMessage = "Pilih minimal satu hari pelaksanaan tugas";
      return false;
    }

    _setLoading(true);
    try {
      final supabase = Supabase.instance.client;
      final myId = supabase.auth.currentUser!.id;

      final roomResponse = await supabase
          .from('rooms')
          .select('id')
          .or('creator_id.eq.$myId,partner_id.eq.$myId')
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (roomResponse == null) throw Exception("Room tidak ditemukan");

      _currentRoomId = roomResponse['id'];
      String activeDaysString = activeDays.join(',');

      final response = await supabase
          .from('tasks')
          .insert({
            'room_id': _currentRoomId!,
            'title': title,
            'schedule_time': scheduleTime,
            'priority': priority,
            'is_repeat': isRepeat,
            'active_days': activeDaysString,
            'assigned_to': null, 
          })
          .select()
          .single();
      final timeParts = scheduleTime.split(':');
      await NotificationService.scheduleTaskNotifications(
        taskId: response['id'].toString(),
        taskTitle: title,
        priority: priority,
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
        activeDays: activeDays,
      );

      _errorMessage = null;
      await loadTasks();
      return true;
    } catch (e) {
      _errorMessage = "Gagal menyimpan kegiatan";
      debugPrint("Error saveTask: $e");
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUnassignedTasks() async {
    _setLoading(true);
    try {
      final myId = Supabase.instance.client.auth.currentUser!.id;
      final response = await Supabase.instance.client
          .from('rooms')
          .select()
          .or('creator_id.eq.$myId,partner_id.eq.$myId')
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response != null) {
        _currentRoomId = response['id'];
        final unassignedResponse = await Supabase.instance.client
            .from('tasks')
            .select()
            .eq('room_id', _currentRoomId!)
            .isFilter('assigned_to', null)
            .order('created_at', ascending: true);

        _unassignedTasks = unassignedResponse;
      }
    } catch (e) {
      debugPrint("Error loading unassigned tasks: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> handleSwipe(int index, bool isRightSwipe) async {
    if (_currentRoomId == null || index >= _unassignedTasks.length) return;
    final task = _unassignedTasks[index];
    final myId = Supabase.instance.client.auth.currentUser!.id;

    try {
      final roomResponse = await Supabase.instance.client
          .from('rooms')
          .select('creator_id, partner_id')
          .eq('id', _currentRoomId!)
          .single();

      final creatorId = roomResponse['creator_id'];
      final partnerId = roomResponse['partner_id'];
      final otherUserId = (myId == creatorId) ? partnerId : creatorId;
      final assignedUserId = isRightSwipe ? myId : otherUserId;

      if (assignedUserId != null) {
        await Supabase.instance.client
            .from('tasks')
            .update({'assigned_to': assignedUserId})
            .eq('id', task['id']);
      }
    } catch (e) {
      debugPrint("Error assigning task: $e");
    }
  }

  Future<void> undoSwipe(int index) async {
    if (_currentRoomId == null || index >= _unassignedTasks.length) return;
    final task = _unassignedTasks[index];
    try {
      await Supabase.instance.client
          .from('tasks')
          .update({'assigned_to': null})
          .eq('id', task['id']);
    } catch (e) {
      debugPrint("Error undo swipe: $e");
    }
  }

  void clearUnassignedTasks() {
    _unassignedTasks.clear();
    notifyListeners();
  }
}
