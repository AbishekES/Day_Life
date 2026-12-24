import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Wraps [FlutterLocalNotifications] for scheduling reminders and alarms.
///
/// Every public method is wrapped in a `try/catch` so that notification
/// failure (missing permission, platform limits, etc.) never crashes the app.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String remindersChannel = 'reminders';
  static const String alarmChannel = 'alarms';

  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    try {
      tzdata.initializeTimeZones();
      const android = AndroidInitializationSettings('ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        settings: const InitializationSettings(android: android, iOS: ios),
        onDidReceiveNotificationResponse: (_) {},
      );
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init failed: $e');
    }
  }

  Future<void> initialize() => _ensureInit();

  /// Requests the runtime notification permission (Android 13+).
  /// Returns `true` when the permission was granted or is not required.
  Future<bool> requestPermission() async {
    await _ensureInit();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return true;
      final granted = await android.requestNotificationsPermission();
      return granted ?? true;
    } catch (e) {
      debugPrint('requestPermission failed: $e');
      return false;
    }
  }

  NotificationDetails _details(String channel) => NotificationDetails(
        android: AndroidNotificationDetails(
          channel,
          channel == alarmChannel ? 'Alarms' : 'Reminders',
          importance: Importance.high,
        ),
      );

  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    String channel = remindersChannel,
  }) async {
    await _ensureInit();
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _details(channel),
      );
    } catch (e) {
      debugPrint('showNow failed: $e');
    }
  }

  /// Schedules a local notification for [at]. No-op for past times.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    String channel = remindersChannel,
  }) async {
    await _ensureInit();
    if (at.isBefore(DateTime.now())) return;
    try {
      final tzLocal = tz.local;
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(at.toLocal(), tzLocal),
        notificationDetails: _details(channel),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      // zonedSchedule can fail on some devices; fall back to minimal details.
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tz.TZDateTime.from(at.toLocal(), tz.local),
          notificationDetails: const NotificationDetails(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (e2) {
        debugPrint('schedule failed: $e -> $e2');
      }
    }
  }

  Future<void> cancel(int id) async {
    await _ensureInit();
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      debugPrint('cancel failed: $e');
    }
  }

  Future<void> cancelAll() async {
    await _ensureInit();
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
