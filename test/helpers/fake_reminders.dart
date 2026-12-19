import 'dart:async';

import 'package:rasikh/services/notifications.dart';
import 'package:rasikh/services/reminder_schedule.dart';

/// How the fake answers a permission request.
enum PermissionBehavior { answer, hang, fail }

/// Records what the app asks of the system and answers as configured.
class FakeReminders implements ReminderService {
  FakeReminders({this.grant = true});

  bool grant;
  bool systemAllows = true;
  bool backgroundRestricted = false;
  PermissionBehavior permission = PermissionBehavior.answer;
  bool applyWorks = true;
  int requests = 0;
  int notificationSettingsOpened = 0;
  int appSettingsOpened = 0;
  final applied = <ReminderSchedule>[];

  /// What [armed] answers: null = cannot tell, else the ids still set.
  /// Defaults to everything applied last (nothing wiped).
  Set<int>? Function(List<int> ids)? armedAnswer;
  final tests = <TestNotification>[];

  @override
  Future<bool> requestPermission() async {
    requests++;
    switch (permission) {
      case PermissionBehavior.answer:
        systemAllows = grant;
        return grant;
      case PermissionBehavior.hang:
        return Completer<bool>().future;
      case PermissionBehavior.fail:
        throw StateError('permission request failed');
    }
  }

  @override
  Future<bool> allowed() async => systemAllows;

  @override
  Future<bool> apply(ReminderSchedule schedule) async {
    applied.add(schedule);
    return applyWorks;
  }

  @override
  Future<bool> sendTest(
    TestNotification test, {
    Duration delay = const Duration(minutes: 1),
  }) async {
    tests.add(test);
    return systemAllows;
  }

  @override
  Future<Set<int>?> armed(List<int> ids) async {
    final answer = armedAnswer;
    if (answer != null) return answer(ids);
    final last = applied.isEmpty ? null : applied.last;
    return {
      for (final r in last?.reminders ?? const <Reminder>[])
        if (ids.contains(r.id)) r.id,
    };
  }

  @override
  Future<ReminderDelivery> delivery() async => ReminderDelivery(
    allowed: systemAllows,
    backgroundRestricted: backgroundRestricted,
  );

  @override
  Future<void> openNotificationSettings() async => notificationSettingsOpened++;

  @override
  Future<void> openAppSettings() async => appSettingsOpened++;
}
