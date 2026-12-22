import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/clock.dart';
import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/ranges.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/choice_card.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/snack.dart';
import '../progress_actions.dart';
import '../progress_view.dart';
import 'map_style.dart';
import 'memorization_map.dart';
import 'unit_state_shape.dart';

/// Shows the details of a map unit with actions to change its state.
Future<void> showUnitSheet(
  BuildContext context, {
  required QuranDivision division,
  required int unit,
}) {
  final messenger = ScaffoldMessenger.of(context);
  return showAppSheet<void>(
    context,
    builder: (_) =>
        _UnitSheet(division: division, unit: unit, messenger: messenger),
  );
}

class _UnitSheet extends ConsumerStatefulWidget {
  const _UnitSheet({
    required this.division,
    required this.unit,
    required this.messenger,
  });

  final QuranDivision division;
  final int unit;

  /// Messenger of the screen below, for the undo line after the sheet closes.
  final ScaffoldMessengerState messenger;

  @override
  ConsumerState<_UnitSheet> createState() => _UnitSheetState();
}

class _UnitSheetState extends ConsumerState<_UnitSheet> {
  /// Whether "mark as memorized" was tapped and the sheet asks how well
  /// the unit is known.
  var _choosing = false;

  QuranDivision get division => widget.division;
  int get unit => widget.unit;

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(progressViewProvider).value;
    if (view == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final info = view.unitInfo(division, unit);
    final today = ref.watch(todayProvider);
    final dates = ref.dateFormatter(context);
    final actions = ref.read(progressActionsProvider);

    String ago(LocalDate date) {
      final days = today.difference(date);
      final when = switch (days) {
        0 => l10n.relToday,
        1 => l10n.relYesterday,
        _ => l10n.relDaysAgo(days, ref.number(days)),
      };
      return l10n.dateWithRelative(dates.short(date), when);
    }

    String ahead(LocalDate date) {
      final days = date.difference(today);
      final when = switch (days) {
        0 => l10n.relToday,
        1 => l10n.relTomorrow,
        _ => l10n.relInDays(days, ref.number(days)),
      };
      return l10n.dateWithRelative(dates.short(date), when);
    }

    Future<void> run(
      Future<List<Event>> Function() action,
      String message,
    ) async {
      Navigator.pop(context);
      final added = await action();
      showSnack(
        widget.messenger,
        message,
        actionLabel: l10n.undo,
        onAction: () => actions.undo(added),
      );
    }

    final title = division == QuranDivision.surah
        ? QuranText(
            l10n.surahUnit(l10n.surahName(unit)),
            fontSize: 24,
            bold: true,
          )
        : Text(
            unitName(l10n, division, unit, ref.number),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          );
    final fmt = ref.rangeFormatter(context);
    final memorizedPart = info.state == UnitState.partial
        ? fmt.ranges(info.memorized)
        : null;

    return SheetScaffold(
      titleWidget: Row(
        children: [
          Expanded(child: title),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 10, 4),
            decoration: BoxDecoration(
              border: Border.all(color: c.line),
              borderRadius: BorderRadius.circular(AppRadii.cardSmall),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StateSwatch(state: info.state, size: 16),
                const SizedBox(width: 6),
                Text(
                  l10n.unitStateLabel(info.state),
                  style: TextStyle(fontSize: 12, color: c.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (memorizedPart != null)
            _Fact(
              label: l10n.unitMemorizedPart,
              child: QuranText(memorizedPart, fontSize: 17),
            ),
          _Fact(
            label: l10n.unitMemorizedOn,
            text: info.lastMemorized == null
                ? l10n.unitNotYet
                : ago(info.lastMemorized!),
          ),
          _Fact(
            label: l10n.unitLastRevised,
            text: info.lastRevised == null
                ? l10n.unitNotYet
                : ago(info.lastRevised!),
          ),
          _Fact(
            label: l10n.unitNextPlanned,
            text: info.nextPlanned == null
                ? l10n.unitNotPlanned(ref.number(ProgressView.projectionDays))
                : ahead(info.nextPlanned!),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_choosing)
            _KnownChoices(
              onChoose: (known) => run(
                () => actions.markMemorized(
                  info.range,
                  info.memorized,
                  today,
                  known: known,
                ),
                l10n.unitMemorizedDone,
              ),
            )
          else
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (info.memorized.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => run(
                      () => actions.markRevised(info.memorized, today),
                      l10n.unitRevisedDone,
                    ),
                    child: Text(l10n.unitMarkRevised),
                  ),
                if (info.memorizedEstablished)
                  OutlinedButton(
                    onPressed: () => run(
                      () => actions.markNeedsRevision(info.memorized, today),
                      l10n.unitNeedsRevisionDone,
                    ),
                    child: Text(l10n.unitMarkNeedsRevision),
                  ),
                if (!info.fullyMemorized)
                  OutlinedButton(
                    onPressed: () => setState(() => _choosing = true),
                    child: Text(l10n.unitMarkMemorized),
                  ),
                if (info.memorized.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => run(
                      () => actions.markNotMemorized(info.range, today),
                      l10n.unitUnmarkedDone,
                    ),
                    child: Text(l10n.unitMarkNotMemorized),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// How well the unit being marked as memorized is known; the first choice
/// (just memorized) is the usual one.
class _KnownChoices extends StatelessWidget {
  const _KnownChoices({required this.onChoose});

  final ValueChanged<MemorizedAs> onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final choices = [
      (MemorizedAs.justMemorized, l10n.unitKnownNew, l10n.unitKnownNewHint),
      (MemorizedAs.solid, l10n.unitKnownSolid, l10n.unitKnownSolidHint),
      (MemorizedAs.weak, l10n.unitKnownWeak, l10n.unitKnownWeakHint),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.unitHowKnownTitle,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        for (final (known, title, hint) in choices)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceCard(
              title: title,
              description: hint,
              selected: false,
              onTap: () => onChoose(known),
            ),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, this.text, this.child});

  final String label;
  final String? text;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(fontSize: 13, color: c.muted)),
          ),
          Expanded(
            child:
                child ??
                Text(text!, style: const TextStyle(fontSize: 14, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
