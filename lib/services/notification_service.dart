import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:plant_new/models/plant_model.dart';

/// Simple wrapper around flutter_local_notifications to handle
/// watering reminders for plants.
class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _notificationsEnabled = true;

  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> initialize() async {
    if (_initialized) return;

    // Timezone setup (required for zonedSchedule)
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.local);

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  /// Ask the user for notification permissions (primarily iOS/macOS).
  Future<void> requestPermissions() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Enable/disable all watering notifications.
  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    if (!enabled) {
      await cancelAll();
    }
  }

  /// Schedule a notification for a specific plant at its next watering time.
  Future<void> scheduleWateringNotification(Plant plant) async {
    if (!_initialized || !_notificationsEnabled) return;

    final now = DateTime.now();
    DateTime scheduled = plant.nextWateringDate;

    // If the next watering date is in the past, schedule for soon (in 1 minute).
    if (scheduled.isBefore(now)) {
      scheduled = now.add(const Duration(minutes: 1));
    }

    final tzScheduled =
        tz.TZDateTime.from(scheduled, tz.local); // local time for device

    final androidDetails = AndroidNotificationDetails(
      'watering_channel',
      'Watering Reminders',
      channelDescription: 'Reminders to water your plants on time',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _plugin.zonedSchedule(
        _notificationIdFromPlant(plant),
        'Time to water ${plant.name}',
        'Your ${plant.type} needs watering today.',
        tzScheduled,
        details,
        // Use inexact scheduling so we don't require the exact alarm permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    } on PlatformException catch (e) {
      // Defensive: avoid crashing UI if the Android side fails (e.g. R8/generic issues).
      debugPrint('Failed to schedule notification: ${e.message}');
    }
  }

  Future<void> cancelForPlant(Plant plant) async {
    if (!_initialized) return;
    await _plugin.cancel(_notificationIdFromPlant(plant));
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  int _notificationIdFromPlant(Plant plant) {
    // Simple stable hash from plant id string.
    return plant.id.hashCode & 0x7fffffff;
  }
}


