import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:rasikh_core/rasikh_core.dart';

import '../app/clock.dart';
import '../app/lifecycle.dart';
import '../data/providers.dart';
import '../features/today/today_controller.dart';
import '../l10n/app_localizations.dart';
import 'notifications.dart';
import 'reminder_schedule.dart';

/// Keeps the scheduled reminders in step with the plan, the event log and
/// the reminder settings. Watched by the app root, so it runs on start, on
/// every resume (the system may have dropped them, e.g. after a force stop)
/// and after every change.
final reminderSyncProvider = Provider<void>((ref) {
  ref.watch(appResumeProvider);
  final view = ref.watch(todayViewProvider).value;
  final enabled = ref.watch(
    settingsProvider.select((s) => s.notificationsEnabled),
  );
  final time = ref.watch(settingsProvider.select((s) => s.notificationTime));
  final language = ref.watch(settingsProvider.select((s) => s.language));
  final digits = ref.watch(settingsProvider.select((s) => s.digits));
  if (view == null) return;

  final text = ReminderText(
    lookupAppLocalizations(Locale(language.name)),
    digits,
  );
  // Today counts only what is left to do.
  final days = [
    for (final day in view.projection)
      day.date == view.today
          ? DayPlan(
              date: day.date,
              restScope: day.restScope,
              tasks: [
                for (final t in view.tasks)
                  if (!t.done) t.task,
              ],
            )
          : day,
  ];
  final schedule = planReminders(
    days: enabled ? days : const [],
    now: ref.read(clockProvider)(),
    time: time,
    text: text,
  );
  final failed = ref.read(reminderFailedProvider.notifier);
  ref.read(reminderServiceProvider).apply(schedule).then((ok) {
    failed.set(!ok);
  });
});
