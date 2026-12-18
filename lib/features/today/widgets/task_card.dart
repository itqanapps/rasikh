import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/plan_text.dart';
import '../../../shared/widgets/meta_separator.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/track_dot.dart';
import '../today_actions.dart';
import '../today_view.dart';
import 'adjust_sheet.dart';
import 'not_today_sheet.dart';

/// An open task: track, why it is suggested, the range, and the actions
/// Done, Adjust and Not today.
class TaskCard extends ConsumerWidget {
  const TaskCard({super.key, required this.view, required this.task});

  final TodayView view;
  final Task task;

  String _why(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    switch (task.info) {
      case NewTaskInfo():
        return l10n.taskWhyNew;
      case NearTaskInfo():
        final rules = view.plan?.rules ?? const <Rule>[];
        return [
          for (final rule in rules)
            if (task.ruleIds.contains(rule.id))
              ?l10n.nearSelector(rule.selector, ref.digits),
        ].join(l10n.listSeparator);
      case FarTaskInfo(:final cycleDay, :final cycleLength, :final cycle):
        return cycleLength == null
            ? l10n.taskWhyFarCycle(ref.number(cycle))
            : l10n.taskWhyFar(ref.number(cycleDay), ref.number(cycleLength));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.rangeFormatter(context);
    final actions = ref.read(todayActionsProvider);
    final byAyahs = switch (task.info) {
      NewTaskInfo(unit: AmountUnit.ayahs) => true,
      _ => false,
    };
    final amount = byAyahs
        ? fmt.ayahCount(task.ranges.size)
        : fmt.pageCount(task.pages);
    final meta = TextStyle(fontSize: 13, color: c.muted);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TrackDot(task.track, size: 10),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.trackLabel(task.track),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.inkSoft,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _why(context, ref),
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 12, color: c.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            QuranText(fmt.ranges(task.ranges), fontSize: 26, bold: true),
            Row(
              children: [
                Text(fmt.pages(task.ranges), style: meta),
                const MetaSeparator(),
                Text(amount, style: meta),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => actions.complete(task, view.today),
                    child: Text(l10n.taskDone),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => showAdjustSheet(context, ref, view, task),
                  child: Text(l10n.taskAdjust),
                ),
                const SizedBox(width: AppSpacing.sm),
                TextButton(
                  onPressed: () => confirmNotToday(context, ref, view, task),
                  child: Text(l10n.taskNotToday),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A task that is done: a quiet row with what was recorded and an undo.
class DoneTaskRow extends ConsumerWidget {
  const DoneTaskRow({super.key, required this.task});

  final TodayTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(AppRadii.cardSmall),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: c.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, size: 14, color: c.primary),
          ),
          const SizedBox(width: 10),
          Text(
            l10n.trackLabel(task.task.track),
            style: TextStyle(fontSize: 14, color: c.muted),
          ),
          const MetaSeparator(),
          Expanded(
            child: QuranText(
              ref.rangeFormatter(context).ranges(task.recordedRanges),
              maxLines: 1,
            ),
          ),
          TextButton(
            onPressed: () => ref.read(todayActionsProvider).undoComplete(task),
            child: Text(l10n.undo),
          ),
        ],
      ),
    );
  }
}
