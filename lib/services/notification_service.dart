import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      macOS: iosSettings,
    );

    await _notifications.initialize(settings);

    tz.initializeTimeZones();
    try {
      final localZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localZone));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;

    var granted = true;

    final androidImpl = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final androidGranted = await androidImpl?.requestNotificationsPermission();
    if (defaultTargetPlatform == TargetPlatform.android && androidGranted != null) {
      granted = granted && androidGranted;
    }

    final iosImpl = _notifications.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    final iosGranted = await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);
    if (defaultTargetPlatform == TargetPlatform.iOS && iosGranted != null) {
      granted = granted && iosGranted;
    }

    final macImpl = _notifications.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
    final macGranted = await macImpl?.requestPermissions(alert: true, badge: true, sound: true);
    if (defaultTargetPlatform == TargetPlatform.macOS && macGranted != null) {
      granted = granted && macGranted;
    }

    return granted;
  }

  Future<bool> scheduleSessionReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    if (kIsWeb) return false;
    if (!_initialized) {
      await initialize();
    }

    final permissionGranted = await requestPermissions();
    if (!permissionGranted) return false;

    final when = tz.TZDateTime.from(scheduledAt, tz.local);

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'session_reminders',
        'Session Reminders',
        channelDescription: 'Reminders for upcoming study sessions',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
    );

    try {
      await _notifications.zonedSchedule(
        id,
        title,
        body,
        when,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      return false;
    }

    return true;
  }
}
