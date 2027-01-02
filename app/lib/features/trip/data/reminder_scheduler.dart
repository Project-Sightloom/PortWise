import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/return_reminders.dart';

abstract interface class ReminderScheduler {
  bool get supported;

  /// Asks for permission if needed. False when it is refused.
  Future<bool> replace(
    List<Reminder> reminders, {
    required String channel,
    required String title,
    required String Function(int minutesBefore) body,
  });

  Future<void> cancel();
}

/// Reminders held by the phone, so they work offline. Delivery can be a few
/// minutes late when the phone is saving battery.
class PhoneReminderScheduler implements ReminderScheduler {
  static final _plugin = FlutterLocalNotificationsPlugin();

  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _open() => _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
  );

  @override
  Future<bool> replace(
    List<Reminder> reminders, {
    required String channel,
    required String title,
    required String Function(int minutesBefore) body,
  }) async {
    if (!supported) return false;
    try {
      await _open();
      final allowed = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      if (allowed == false) return false;
      await _cancelOwn();
      for (final reminder in reminders) {
        await _plugin.zonedSchedule(
          id: reminder.minutesBefore,
          title: title,
          body: body(reminder.minutesBefore),
          // An instant in UTC, so a phone time zone change cannot move it.
          scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'return',
              channel,
              importance: Importance.high,
              priority: Priority.high,
              // Hides the text on a locked screen.
              visibility: NotificationVisibility.private,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _cancelOwn() async {
    for (final offset in reminderOffsets) {
      await _plugin.cancel(id: offset);
    }
  }

  @override
  Future<void> cancel() async {
    if (!supported) return;
    try {
      await _open();
      await _cancelOwn();
    } catch (_) {
      // Nothing was scheduled.
    }
  }
}
