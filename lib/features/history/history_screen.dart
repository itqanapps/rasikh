import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/clock.dart';
import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/formatters.dart';
import '../../shared/format/plan_text.dart';
import '../../shared/widgets/bottom_inset.dart';
import '../../shared/widgets/quran_text.dart';
import '../../shared/widgets/range_picker_sheet.dart';
import '../../shared/widgets/snack.dart';
import '../today/today_actions.dart';
import 'history_view.dart';

/// Opens the history page.
void openHistory(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const HistoryScreen()));

/// The event log grouped by day, filterable, with edit and delete.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  HistoryFilter _filter = HistoryFilter.all;

  String _filterLabel(AppLocalizations l10n, HistoryFilter f) => switch (f) {
    HistoryFilter.all => l10n.historyAll,
    HistoryFilter.memorized => l10n.trackNew,
    HistoryFilter.near => l10n.trackNear,
    HistoryFilter.far => l10n.trackFar,
    HistoryFilter.imported => l10n.eventImported,
    HistoryFilter.other => l10n.historyOther,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final events = ref.watch(eventsProvider);
    final plan = ref.watch(activePlanProvider).value;
    final dates = ref.dateFormatter(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 8),
            child: Row(
              children: [
                for (final f in HistoryFilter.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      label: Text(_filterLabel(l10n, f)),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: events.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('$error')),
              data: (events) {
                final days = groupHistory(events, _filter, plan);
                if (days.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.historyEmpty,
                      style: TextStyle(color: c.muted),
                    ),
                  );
                }
                return ListView.builder(
                  padding: withBottomInset(
                    context,
                    const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
                  ),
                  itemCount: days.length,
                  itemBuilder: (context, i) {
                    final (date, list) = days[i];
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 4,
                              bottom: 6,
                            ),
                            child: Text(
                              dates.full(date),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.muted,
                              ),
                            ),
                          ),
                          for (final e in list)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: _EntryRow(event: e, plan: plan),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

enum _Action { range, date, delete }

class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.event, required this.plan});

  final Event event;
  final Plan? plan;

  Future<void> _run(BuildContext context, WidgetRef ref, _Action action) async {
    final actions = ref.read(todayActionsProvider);
    final l10n = AppLocalizations.of(context);
    final e = event;
    switch (action) {
      case _Action.range:
        if (e is! RangeEvent) return;
        final range = await showRangePickerSheet(
          context,
          title: l10n.entryEdit,
          initial: e.range,
        );
        if (range != null) await actions.editRange(e, range);
      case _Action.date:
        final today = ref.read(todayProvider);
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime(e.date.year, e.date.month, e.date.day),
          firstDate: DateTime(2000),
          lastDate: DateTime(today.year, today.month, today.day),
        );
        if (picked != null) {
          await actions.editDate(e, LocalDate.fromDateTime(picked));
        }
      case _Action.delete:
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
    final c = context.colors;
    final e = event;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsetsDirectional.only(start: 14),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              l10n.eventLabel(e, isNearRule: (id) => isNearRevision(plan, id)),
              style: TextStyle(fontSize: 13, color: c.muted),
            ),
          ),
          Expanded(
            child: e is RangeEvent
                ? QuranText(
                    ref.rangeFormatter(context).range(e.range),
                    fontSize: 18,
                  )
                : const SizedBox.shrink(),
          ),
          PopupMenuButton<_Action>(
            tooltip: l10n.entryMenu,
            icon: Icon(Icons.more_vert, color: c.muted, size: 20),
            onSelected: (a) => _run(context, ref, a),
            itemBuilder: (_) => [
              if (e is RangeEvent)
                PopupMenuItem(
                  value: _Action.range,
                  child: Text(l10n.entryEdit),
                ),
              PopupMenuItem(
                value: _Action.date,
                child: Text(l10n.entryEditDate),
              ),
              PopupMenuItem(
                value: _Action.delete,
                child: Text(l10n.entryDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
