import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/task.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  late FlutterLocalNotificationsPlugin _notificationsPlugin;
  late AndroidNotificationDetails _androidNotificationDetails;
  late DarwinNotificationDetails _iosNotificationDetails;

  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> initialize() async {
    try {
      _notificationsPlugin = FlutterLocalNotificationsPlugin();

      tz_data.initializeTimeZones();

      _androidNotificationDetails = const AndroidNotificationDetails(
        'schedule_app_channel',
        'Schedule App Notifications',
        channelDescription: 'Notifications for scheduled tasks',
        importance: Importance.high,
        priority: Priority.high,
      );

      _iosNotificationDetails = const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();

      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      );

      await _notificationsPlugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      await _requestPermissions();
    } catch (e, stackTrace) {
      debugPrint('Notification initialization error: $e');
      debugPrintStack(stackTrace: stackTrace);
      // Don't crash the app if notifications fail
    }
  }

  Future<void> _requestPermissions() async {
    try {
      if (Platform.isAndroid) {
        final androidPlugin = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        if (androidPlugin != null) {
          await androidPlugin.requestNotificationsPermission();
        }
      }

      if (Platform.isIOS) {
        final iosPlugin = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        if (iosPlugin != null) {
          await iosPlugin.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint('Permission request error: $e');
      debugPrintStack(stackTrace: stackTrace);
      // Continue even if permissions fail
    }
  }

  void _onNotificationTapped(NotificationResponse details) {}

  Future<bool> scheduleTaskReminder(Task task, {int minutesBefore = 15}) async {
    try {
      final reminderTime = task.scheduledTime.subtract(
        Duration(minutes: minutesBefore),
      );

      if (reminderTime.isBefore(DateTime.now())) return false;

      final tzTime = tz.TZDateTime.from(reminderTime, tz.local);

      await _notificationsPlugin.zonedSchedule(
        id: task.id!,
        title: 'Task Reminder',
        body: task.title,
        scheduledDate: tzTime,
        notificationDetails: NotificationDetails(
          android: _androidNotificationDetails,
          iOS: _iosNotificationDetails,
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'task_${task.id}',
      );

      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> scheduleTaskNotification(Task task) async {
    try {
      if (task.scheduledTime.isBefore(DateTime.now())) return false;

      final tzTime = tz.TZDateTime.from(task.scheduledTime, tz.local);

      await _notificationsPlugin.zonedSchedule(
        id: task.id!,
        title: 'Task Due',
        body: '${task.title} is due now!',
        scheduledDate: tzTime,
        notificationDetails: NotificationDetails(
          android: _androidNotificationDetails,
          iOS: _iosNotificationDetails,
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'task_${task.id}',
      );

      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    await _notificationsPlugin.show(
      id: DateTime.now().millisecondsSinceEpoch.toInt(),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: _androidNotificationDetails,
        iOS: _iosNotificationDetails,
      ),
      payload: payload,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id: id);
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return _notificationsPlugin.pendingNotificationRequests();
  }

  Future<bool> hasNotificationPending(int taskId) async {
    final pending = await getPendingNotifications();
    return pending.any((n) => n.id == taskId);
  }
}
