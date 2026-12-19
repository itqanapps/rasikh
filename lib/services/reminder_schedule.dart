import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:rasikh_core/rasikh_core.dart';

import '../l10n/app_localizations.dart';
import '../shared/format/digits.dart';
import '../shared/format/ranges.dart';

/// One daily reminder to show at [at] (local time).
final class Reminder {
  const Reminder({
    required this.id,
    required this.date,
    required this.at,
    required this.title,
    required this.body,
  });

  /// Notification id, unique per day (see [reminderId]).
  final int id;

  final LocalDate date;

  /// When to show it, in local time.
  final DateTime at;

  final String title;
  final String body;

  @override
  String toString() => 'Reminder($date $at: $body)';
}

/// The reminders to schedule, and whether today needs none any more.
final class ReminderSchedule {
  const ReminderSchedule({
    required this.reminders,
    required this.today,
    required this.todayClear,
    required this.channelName,
    required this.channelDescription,
  });

  final List<Reminder> reminders;

  final LocalDate today;

  /// Today has nothing left (all done, rest or nothing planned), so a
  /// reminder already shown today can be dismissed.
  final bool todayClear;

  /// Notification channel name and description, shown in the system's app
  /// settings.
  final String channelName;
  final String channelDescription;
}

/// The notification id of the reminder for [date], e.g. 20261219.
int reminderId(LocalDate date) =>
    date.year * 10000 + date.month * 100 + date.day;

/// Plans one reminder per day at [time] for the [days] given (today first),
/// at most [maxDays] days from today.
///
/// [days] holds what is left to do on each day: for today only the tasks not
/// yet done. Days without tasks (rest days, nothing planned, all done) get
/// no reminder, nor does any time that is not at least a minute after [now].
ReminderSchedule planReminders({
  required List<DayPlan> days,
  required DateTime now,
  required TimeOfDay time,
  required ReminderText text,
  int maxDays = 14,
}) {
  final today = LocalDate.fromDateTime(now);
  final earliest = now.add(const Duration(minutes: 1));
  var todayClear = true;
  final reminders = <Reminder>[];
  for (final day in days) {
    final offset = day.date.difference(today);
    if (offset < 0 || offset >= maxDays) continue;
    if (day.tasks.isEmpty) continue;
    if (offset == 0) todayClear = false;
    final at = DateTime(
      day.date.year,
      day.date.month,
      day.date.day,
      time.hour,
      time.minute,
    );
    if (at.isBefore(earliest)) continue;
    reminders.add(
      Reminder(
        id: reminderId(day.date),
        date: day.date,
        at: at,
        title: text.title,
        body: text.body(day.tasks),
      ),
    );
  }
  return ReminderSchedule(
    reminders: reminders,
    today: today,
    todayClear: todayClear,
    channelName: text.l10n.notifyTitle,
    channelDescription: text.l10n.reminderChannelDescription,
  );
}

/// Reminder title and body text, e.g. «حفظ: الملك ١–١٠، ومراجعتان».
class ReminderText {
  ReminderText(this.l10n, DigitStyle digits)
    : _digits = digits,
      _format = RangeFormatter(l10n, digits);

  final AppLocalizations l10n;
  final DigitStyle _digits;
  final RangeFormatter _format;

  String get title => l10n.reminderTitle;

  /// A one-line summary of [tasks] (not empty).
  String body(List<Task> tasks) {
    Task? newTask;
    final revisions = <Task>[];
    for (final task in tasks) {
      if (task.track == Track.newMemorization) {
        newTask = task;
      } else {
        revisions.add(task);
      }
    }
    if (newTask != null) {
      final range = _format.ranges(newTask.ranges, max: 1);
      if (revisions.isEmpty) return l10n.reminderNew(range);
      return l10n.reminderNewAndRevisions(
        range,
        revisions.length,
        formatInt(revisions.length, _digits),
      );
    }
    final all = RangeSet([for (final t in revisions) ...t.ranges.ranges]);
    return l10n.reminderRevise(_format.ranges(all, max: 2));
  }
}
