import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminder_schedule.dart';

/// Shows the daily reminders through the system.
abstract interface class ReminderService {
  /// Asks the system to allow notifications (Android 13+ shows a prompt).
  /// Returns whether they are allowed.
  Future<bool> requestPermission();

  /// Whether the system currently allows notifications for the app.
  Future<bool> allowed();

  /// Replaces every scheduled reminder with [schedule]. Also dismisses
  /// today's shown reminder when today has nothing left to do.
  Future<void> apply(ReminderSchedule schedule);
}

/// The reminder service. Overridden in `main` with
/// [LocalNotificationsReminders]; tests keep this no-op default.
final reminderServiceProvider = Provider<ReminderService>(
  (ref) => const NoReminders(),
);

/// Whether the system allows notifications. Re-read whenever a screen that
/// shows it is opened again.
final notificationsAllowedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(reminderServiceProvider).allowed(),
);

/// A service that does nothing (tests, unsupported platforms).
class NoReminders implements ReminderService {
  const NoReminders();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> allowed() async => true;

  @override
  Future<void> apply(ReminderSchedule schedule) async {}
}

/// Reminders through `flutter_local_notifications` (Android).
///
/// Uses inexact alarms, so no exact-alarm permission is needed; a reminder
/// may arrive a few minutes late. The plugin reschedules after a reboot.
class LocalNotificationsReminders implements ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  ReminderSchedule? _next;
  bool _applying = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
  );

  @override
  Future<bool> requestPermission() async {
    await _init();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> allowed() async {
    await _init();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  /// Applies [schedule]. Calls that arrive while one is being applied are
  /// coalesced: only the latest schedule is applied next.
  @override
  Future<void> apply(ReminderSchedule schedule) async {
    _next = schedule;
    if (_applying) return;
    _applying = true;
    try {
      await _init();
      while (_next != null) {
        final next = _next!;
        _next = null;
        await _replace(next);
      }
    } on Object catch (e) {
      debugPrint('Scheduling reminders failed: $e');
    } finally {
      _applying = false;
    }
  }

  Future<void> _replace(ReminderSchedule schedule) async {
    await _plugin.cancelAllPendingNotifications();
    if (schedule.todayClear) {
      await _plugin.cancel(id: reminderId(schedule.today));
    }
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminder',
        schedule.channelName,
        channelDescription: schedule.channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        category: AndroidNotificationCategory.reminder,
      ),
    );
    final now = DateTime.now();
    for (final r in schedule.reminders) {
      if (!r.at.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        // The local wall-clock time as an absolute instant; schedules are
        // rebuilt on every app start, so time zone changes are picked up.
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
