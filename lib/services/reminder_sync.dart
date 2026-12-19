import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:rasikh_core/rasikh_core.dart';

import '../app/clock.dart';
import '../app/lifecycle.dart';
import '../data/providers.dart';
import '../data/settings.dart';
import '../features/today/today_controller.dart';
import '../l10n/app_localizations.dart';
import 'diagnostics/log_error.dart';
import 'notifications.dart';
import 'reminder_schedule.dart';
import 'reminder_watch.dart';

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
  final now = ref.read(clockProvider)();
  syncReminders(
    service: ref.read(reminderServiceProvider),
    watch: ref.read(reminderWatchProvider),
    schedule: schedule,
    settings: '$enabled ${time.hour}:${time.minute}',
    now: now,
    onWiped: (expected) => noteRemindersWiped(ref, expected, now),
  ).then((ok) => failed.set(!ok));
});

/// No new note for this long after the user dismissed one.
const reminderNoteQuiet = Duration(days: 7);

/// Logs that the system dropped [expected] scheduled reminders and asks
/// Today to show a note, unless one was dismissed recently.
Future<void> noteRemindersWiped(Ref ref, int expected, DateTime now) async {
  logError('reminders.wiped', RemindersWiped(expected));
  final settings = ref.read(settingsProvider);
  final dismissed = settings.reminderNoteDismissedAt;
  if (settings.reminderWipedAt != null) return;
  if (dismissed != null && now.difference(dismissed) < reminderNoteQuiet) {
    return;
  }
  await ref
      .read(settingsProvider.notifier)
      .set(SettingKeys.reminderWipedAt, now);
}
