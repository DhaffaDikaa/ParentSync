// lib/data/services/notification_service.dart
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotificationService {
  static GlobalKey<NavigatorState>? _navigatorKey;

  static const Map<String, List<int>> _priorityOffsets = {
    'Low': [0],
    'Normal': [-5, 0, 5],
    'Urgent': [-15, -10, -5, -2, 0, 1, 2, 5, 10, 15],
  };

  static Future<void> initialize(GlobalKey<NavigatorState> navigatorKey) async {
    _navigatorKey = navigatorKey;

    await AwesomeNotifications().initialize(null, [
      NotificationChannel(
        channelGroupKey: 'basic_channel_group',
        channelKey: 'basic_channel',
        channelName: 'Notifikasi Biasa',
        channelDescription: 'Channel untuk notifikasi pengingat biasa',
        defaultColor: const Color(0xFF5B9BAA),
        ledColor: Colors.white,
        importance: NotificationImportance.High,
      ),
      NotificationChannel(
        channelGroupKey: 'urgent_channel_group',
        channelKey: 'urgent_channel',
        channelName: 'Panggilan Darurat',
        channelDescription: 'Channel untuk layar penuh tugas penting',
        defaultColor: const Color(0xFFE53935),
        ledColor: Colors.red,
        importance: NotificationImportance.Max,
        channelShowBadge: true,
        locked: true,
        playSound: true,
        soundSource: 'resource://raw/ringtone',
      ),
    ]);

    await _ensureAllPermissions();

    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
    );
  }

  static Future<void> _ensureAllPermissions() async {
    try {
      bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
      if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }

      final precise = await AwesomeNotifications().checkPermissionList(
        permissions: [NotificationPermission.PreciseAlarms],
      );
      if (precise.isEmpty) {
        await AwesomeNotifications().requestPermissionToSendNotifications(
          permissions: [NotificationPermission.PreciseAlarms],
        );
      }
    } catch (e) {
      debugPrint("Error requesting notification permissions: $e");
    }
  }

  @pragma('vm:entry-point')
  static Future<void> onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    if (receivedAction.channelKey == 'urgent_channel') {
      final title = receivedAction.payload?['title'] ?? 'Tugas Penting';
      final id = receivedAction.payload?['id'] ?? 'unknown_id';

      if (_navigatorKey?.currentContext != null) {
        _navigatorKey!.currentContext!.go(
          '/urgent-call',
          extra: {'title': title, 'id': id},
        );
      }
    }
  }

  static Future<void> initializeAndSaveToken() async {
    try {
      NotificationSettings settings = await FirebaseMessaging.instance
          .requestPermission(alert: true, badge: true, sound: true);

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        String? token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          final userId = Supabase.instance.client.auth.currentUser?.id;
          if (userId != null) {
            await Supabase.instance.client
                .from('profiles')
                .update({'fcm_token': token})
                .eq('id', userId);
            debugPrint("FCM Token berhasil disimpan: $token");
          }
        }
      }
    } catch (e) {
      debugPrint("Gagal menginisialisasi FCM Token: $e");
    }
  }

  static int _baseIdFor(String taskId) => taskId.hashCode.abs() % 100000;

  static int _idFor(String taskId, int weekday, int offsetIndex) {

    return _baseIdFor(taskId) * 100 + weekday * 10 + offsetIndex;
  }

  static Future<void> cancelTaskNotifications(String taskId) async {
    for (int weekday = 1; weekday <= 7; weekday++) {
      for (int offsetIndex = 0; offsetIndex < 10; offsetIndex++) {
        await AwesomeNotifications().cancel(
          _idFor(taskId, weekday, offsetIndex),
        );
      }
    }
  }

  static Map<String, int> _shiftWeekdayTime(
    int weekday,
    int hour,
    int minute,
    int offsetMinutes,
  ) {
    final base = DateTime(2024, 1, weekday, hour, minute);
    final shifted = base.add(Duration(minutes: offsetMinutes));
    return {
      'weekday': shifted.weekday,
      'hour': shifted.hour,
      'minute': shifted.minute,
    };
  }

  static Future<void> scheduleTaskNotifications({
    required String taskId,
    required String taskTitle,
    required String priority,
    required int hour,
    required int minute,
    required List<int> activeDays,
  }) async {
    await cancelTaskNotifications(taskId);
    await _ensureAllPermissions();

    final offsets = _priorityOffsets[priority] ?? _priorityOffsets['Normal']!;
    final isUrgent = priority == 'Urgent';

    for (final weekday in activeDays) {
      for (int i = 0; i < offsets.length; i++) {
        final offset = offsets[i];
        final shifted = _shiftWeekdayTime(weekday, hour, minute, offset);
        final id = _idFor(taskId, weekday, i);

        String title;
        String body;
        if (offset < 0) {
          title = isUrgent ? '🚨 URGENT: $taskTitle' : 'Pengingat Tugas';
          body = 'Segera bersiap! $taskTitle dalam ${-offset} menit.';
        } else if (offset == 0) {
          title = isUrgent ? '🚨 URGENT: $taskTitle' : 'Waktunya Tugas!';
          body = 'Waktunya untuk mengerjakan $taskTitle';
        } else {
          title = isUrgent ? '🚨 URGENT: $taskTitle' : 'Tugas Belum Selesai?';
          body = isUrgent
              ? 'Tugas $taskTitle terlewat $offset menit! Segera selesaikan!'
              : 'Anda belum menyelesaikan $taskTitle. Yuk segera dikerjakan!';
        }

        await _scheduleWeeklyNotification(
          id: id,
          title: title,
          body: body,
          weekday: shifted['weekday']!,
          hour: shifted['hour']!,
          minute: shifted['minute']!,
          isHighPriority: isUrgent,
          payload: isUrgent ? {'title': taskTitle, 'id': taskId} : null,
        );
      }
    }
  }

  static Future<void> _scheduleWeeklyNotification({
    required int id,
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
    bool isHighPriority = false,
    Map<String, String>? payload,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: isHighPriority ? 'urgent_channel' : 'basic_channel',
          title: title,
          body: body,
          category: isHighPriority
              ? NotificationCategory.Call
              : NotificationCategory.Reminder,
          wakeUpScreen: isHighPriority,
          fullScreenIntent: isHighPriority,
          payload: payload,
        ),
        schedule: NotificationCalendar(
          weekday: weekday,
          hour: hour,
          minute: minute,
          second: 0,
          millisecond: 0,
          repeats: true,
          allowWhileIdle: true,
          preciseAlarm: true,
        ),
      );
    } catch (e) {
      debugPrint("Error scheduling notification id=$id: $e");
    }
  }

  static Future<void> testUrgentCall(String taskTitle) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecond,
        channelKey: 'urgent_channel',
        title: '🚨 PANGGILAN DARURAT',
        body: 'Segera kerjakan: $taskTitle',
        category: NotificationCategory.Call,
        wakeUpScreen: true,
        fullScreenIntent: true,
        payload: {'title': taskTitle, 'id': 'test_123'},
      ),
      schedule: NotificationCalendar.fromDate(
        date: DateTime.now().add(const Duration(seconds: 5)),
        preciseAlarm: true,
        allowWhileIdle: true,
      ),
    );
  }

  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecond,
          channelKey: 'urgent_channel',
          title: title,
          body: body,
          category: NotificationCategory.Call,
          wakeUpScreen: true,
          fullScreenIntent: true,
          payload: {'title': title, 'id': 'db_notification'},
        ),
      );
    } catch (e) {
      debugPrint("Error showing notification: $e");
    }
  }
}
