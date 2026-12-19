import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/plan_text.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/range_picker_sheet.dart';
import '../../../shared/widgets/snack.dart';
import '../today_actions.dart';
import '../today_view.dart';

/// A row with a label column and content, in the day details style.
/// Shared by the day details and the Today tab.
class DayRow extends StatelessWidget {
  const DayRow({
    super.key,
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

/// A planned task: track and ranges, read-only.
class PlannedRow extends ConsumerWidget {
  const PlannedRow({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DayRow(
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

/// A recorded event with a menu to edit its range or delete it (with an
/// undo snack bar).
class EntryRow extends ConsumerWidget {
  const EntryRow({super.key, required this.view, required this.event});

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
        showSnack(
          messenger,
          l10n.entryDeleted,
          actionLabel: l10n.undo,
          onAction: () => actions.restore(e),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final e = event;
    return DayRow(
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
