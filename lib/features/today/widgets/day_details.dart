import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/plan_text.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/range_picker_sheet.dart';
import '../today_actions.dart';
import '../today_controller.dart';
import '../today_view.dart';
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
        for (final e in view.eventsOn(date)) _EntryRow(view: view, event: e)
      else
        for (final t in projected?.tasks ?? const <Task>[])
          _PlannedRow(task: t),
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

/// A row with a label column and content, in the day details style.
class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    this.content,
    this.trailing,
    this.planned = false,
  });

  final String label;
  final Widget? content;
  final Widget? trailing;

  /// Planned rows are lighter: no fill.
  final bool planned;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: EdgeInsetsDirectional.only(
        start: 14,
        end: trailing == null ? 14 : 0,
      ),
      decoration: BoxDecoration(
        color: planned ? null : c.surface,
        border: Border.all(color: planned ? c.separator : c.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(fontSize: 13, color: c.muted)),
          ),
          Expanded(child: content ?? const SizedBox.shrink()),
          ?trailing,
        ],
      ),
    );
  }
}

class _PlannedRow extends ConsumerWidget {
  const _PlannedRow({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _Row(
      planned: true,
      label: AppLocalizations.of(context).trackLabel(task.track),
      content: QuranText(
        ref.rangeFormatter(context).ranges(task.ranges),
        fontSize: 18,
      ),
    );
  }
}

enum _EntryAction { edit, delete }

class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.view, required this.event});

  final TodayView view;
  final Event event;

  bool _isNearRule(String? ruleId) {
    if (ruleId == null) return true;
    for (final rule in view.plan?.rules ?? const <Rule>[]) {
      if (rule.id == ruleId) return rule.kind == RuleKind.near;
    }
    return false;
  }

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    _EntryAction action,
  ) async {
    final actions = ref.read(todayActionsProvider);
    final l10n = AppLocalizations.of(context);
    final e = event;
    switch (action) {
      case _EntryAction.edit:
        if (e is! RangeEvent) return;
        final range = await showRangePickerSheet(
          context,
          title: l10n.entryEdit,
          initial: e.range,
        );
        if (range != null) await actions.editRange(e, range);
      case _EntryAction.delete:
        final messenger = ScaffoldMessenger.of(context);
        await actions.delete(e);
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.entryDeleted),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () => actions.restore(e),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final e = event;
    return _Row(
      label: l10n.eventLabel(e, isNearRule: _isNearRule),
      content: e is RangeEvent
          ? QuranText(ref.rangeFormatter(context).range(e.range), fontSize: 18)
          : null,
      trailing: PopupMenuButton<_EntryAction>(
        tooltip: l10n.entryMenu,
        icon: Icon(Icons.more_vert, color: context.colors.muted, size: 20),
        onSelected: (a) => _onAction(context, ref, a),
        itemBuilder: (_) => [
          if (e is RangeEvent)
            PopupMenuItem(
              value: _EntryAction.edit,
              child: Text(l10n.entryEdit),
            ),
          PopupMenuItem(
            value: _EntryAction.delete,
            child: Text(l10n.entryDelete),
          ),
        ],
      ),
    );
  }
}
