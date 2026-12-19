import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../today_actions.dart';
import '../today_controller.dart';
import '../today_view.dart';
import 'day_rows.dart';
import 'log_sheet.dart';

/// Details of a day other than today: what was recorded on a past day (with
/// edit and delete), or the preview of a future day with the option to make
/// it a rest day.
class DayDetails extends ConsumerWidget {
  const DayDetails({super.key, required this.view, required this.date});

  final TodayView view;
  final LocalDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final past = view.kind(date) == DayKind.past;
    final rest = view.restScope(date) == RestScope.all;
    final restEntry = view.dateRestOn(date);
    final plan = view.plan;
    final actions = ref.read(todayActionsProvider);
    final projected = past ? null : view.projected(date);

    final rows = <Widget>[
      if (past)
        for (final e in view.eventsOn(date)) EntryRow(view: view, event: e)
      else
        for (final t in projected?.tasks ?? const <Task>[]) PlannedRow(task: t),
    ];
    final empty = past
        ? l10n.dayEmpty
        : projected == null
        ? l10n.dayNoPreview
        : l10n.dayNothingPlanned;

    Widget? action;
    if (past) {
      action = OutlinedButton.icon(
        onPressed: () => showLogSheet(context, ref, date),
        icon: const Icon(Icons.add, size: 18),
        label: Text(l10n.dayAdd),
      );
    } else if (plan != null && restEntry != null) {
      action = OutlinedButton(
        onPressed: () => actions.clearRest(plan, date),
        child: Text(l10n.dayCancelRest),
      );
    } else if (plan != null && !rest) {
      action = OutlinedButton(
        onPressed: () => actions.setRest(plan, date, RestScope.all),
        child: Text(l10n.dayMakeRest),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                ref.dateFormatter(context).short(date),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              rest
                  ? l10n.restDayTitle
                  : past
                  ? l10n.dayDone
                  : l10n.dayPlanned,
              style: TextStyle(fontSize: 12, color: c.muted),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (rows.isEmpty && !(rest && !past))
          Text(
            empty,
            style: TextStyle(fontSize: 14, color: c.muted, height: 1.7),
          ),
        if (rest && !past && restEntry == null)
          Text(
            l10n.dayRestFromPlan,
            style: TextStyle(fontSize: 14, color: c.muted, height: 1.7),
          ),
        for (final row in rows) ...[row, const SizedBox(height: AppSpacing.sm)],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ?action,
            TextButton(
              onPressed: () =>
                  ref.read(selectedDayProvider.notifier).select(null),
              child: Text(l10n.dayBackToToday),
            ),
          ],
        ),
      ],
    );
  }
}
