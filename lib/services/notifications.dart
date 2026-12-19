import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'reminder_schedule.dart';

/// How likely reminders are to reach the user, as far as the app can tell.
final class ReminderDelivery {
  const ReminderDelivery({
    this.allowed = true,
    this.backgroundRestricted = false,
    this.batteryOptimized = false,
  });

  /// The system allows the app's notifications.
  final bool allowed;

  /// The user (or the system) restricted the app's background work, which
  /// can drop scheduled reminders.
  final bool backgroundRestricted;

  /// Battery optimization applies to the app (the default on Android); some
  /// phones then delay or drop reminders.
  final bool batteryOptimized;
}

/// A notification shown on request to check that reminders arrive.
final class TestNotification {
  const TestNotification({
    required this.title,
    required this.body,
    required this.laterBody,
    required this.channelName,
    required this.channelDescription,
  });

  final String title;

  /// Text of the one shown at once.
  final String body;

  /// Text of the one scheduled a minute later.
  final String laterBody;

  final String channelName;
  final String channelDescription;
}

/// Shows the daily reminders through the system.
abstract interface class ReminderService {
  /// Asks the system to allow notifications (Android 13+ shows a prompt).
  /// Returns whether they are allowed.
  Future<bool> requestPermission();

  /// Whether the system currently allows notifications for the app.
  Future<bool> allowed();

  /// Replaces every scheduled reminder with [schedule]. Also dismisses
  /// today's shown reminder when today has nothing left to do. Returns
  /// whether it worked; failures are logged.
  Future<bool> apply(ReminderSchedule schedule);

  /// Shows [test] now and schedules it again about [delay] later, the same
  /// way as the daily reminders. Returns whether both were handed to the
  /// system.
  Future<bool> sendTest(
    TestNotification test, {
    Duration delay = const Duration(minutes: 1),
  });

  /// Which of the reminder [ids] still have their alarm set in the
  /// system, or null when that cannot be told.
  Future<Set<int>?> armed(List<int> ids);

  /// What might keep reminders from arriving.
  Future<ReminderDelivery> delivery();

  /// Opens the system's notification settings for the app.
  Future<void> openNotificationSettings();

  /// Opens the app's page in the system settings (battery, background).
  Future<void> openAppSettings();
}

/// The reminder service. Overridden in `main` with the Android one; tests
/// keep this no-op default.
final reminderServiceProvider = Provider<ReminderService>(
  (ref) => const NoReminders(),
);

/// Whether the system allows notifications. Re-read whenever a screen that
/// shows it is opened again.
final notificationsAllowedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(reminderServiceProvider).allowed(),
);

/// What might keep reminders from arriving. Re-read when a screen showing
/// it is opened again.
final reminderDeliveryProvider = FutureProvider.autoDispose<ReminderDelivery>(
  (ref) => ref.watch(reminderServiceProvider).delivery(),
);

/// Whether the last attempt to schedule the reminders failed.
final reminderFailedProvider = NotifierProvider<ReminderFailed, bool>(
  ReminderFailed.new,
);

class ReminderFailed extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool failed) => state = failed;
}

/// A service that does nothing (tests, unsupported platforms).
class NoReminders implements ReminderService {
  const NoReminders();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> allowed() async => true;

  @override
  Future<bool> apply(ReminderSchedule schedule) async => true;

  @override
  Future<bool> sendTest(
    TestNotification test, {
    Duration delay = const Duration(minutes: 1),
  }) async => true;

  @override
  Future<Set<int>?> armed(List<int> ids) async => null;

  @override
  Future<ReminderDelivery> delivery() async => const ReminderDelivery();

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> openAppSettings() async {}
}
