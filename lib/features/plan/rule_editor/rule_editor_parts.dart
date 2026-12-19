import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/directional_chevron.dart';
import '../../../shared/widgets/list_card.dart';
import '../../../shared/widgets/number_stepper.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/range_picker_sheet.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../plan_wording.dart';
import '../widgets/plan_sections.dart';
import 'rule_editor_screen.dart';
import 'rule_form.dart';

/// Step one: which material the rule covers.
class SelectorChoices extends ConsumerWidget {
  const SelectorChoices({
    super.key,
    required this.form,
    required this.onChanged,
  });

  final RuleForm form;
  final void Function(VoidCallback) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.rangeFormatter(context);
    String title(SelectorKind k) => switch (k) {
      SelectorKind.memDays => l10n.selMemDays,
      SelectorKind.calDays => l10n.selCalDays,
      SelectorKind.lastPages => l10n.selLastPages,
      SelectorKind.established => l10n.poolEstablished,
      SelectorKind.allMemorized => l10n.poolAllMemorized,
      SelectorKind.fixedRange => l10n.selFixedRange,
    };
    String hint(SelectorKind k) => switch (k) {
      SelectorKind.memDays => l10n.selMemDaysHint,
      SelectorKind.calDays => l10n.selCalDaysHint,
      SelectorKind.lastPages => l10n.selLastPagesHint,
      SelectorKind.established => l10n.selEstablishedHint,
      SelectorKind.allMemorized => l10n.selAllHint,
      SelectorKind.fixedRange => l10n.selFixedRangeHint,
    };

    Future<void> addRange() async {
      final range = await showRangePickerSheet(
        context,
        title: l10n.selFixedRangeAdd,
        initial: form.ranges.isEmpty ? Quran.surah(67).range : form.ranges.last,
      );
      if (range != null) onChanged(() => form.ranges = [...form.ranges, range]);
    }

    return ListCard(
      children: [
        for (final k in SelectorKind.values)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                selected: form.selector == k,
                inMutuallyExclusiveGroup: true,
                child: ListRow(
                  leading: RadioDot(selected: form.selector == k),
                  title: title(k),
                  subtitle: hint(k),
                  chevron: false,
                  onTap: () => onChanged(() => form.selector = k),
                ),
              ),
              if (form.selector == k && k.hasCount)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(46, 0, 14, 12),
                  child: NumberStepper(
                    label: l10n.selCount,
                    value: form.count,
                    min: 1,
                    max: k == SelectorKind.lastPages ? 100 : 30,
                    onChanged: (v) => onChanged(() => form.count = v),
                  ),
                ),
              if (form.selector == k && k == SelectorKind.fixedRange)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(46, 0, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, r) in form.ranges.indexed)
                        Row(
                          children: [
                            Expanded(
                              child: QuranText(fmt.range(r), fontSize: 18),
                            ),
                            IconButton(
                              tooltip: l10n.removeRange,
                              icon: Icon(Icons.close, size: 18, color: c.muted),
                              onPressed: () => onChanged(
                                () =>
                                    form.ranges = [...form.ranges]..removeAt(i),
                              ),
                            ),
                          ],
                        ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: addRange,
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(l10n.selFixedRangeAdd),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Step two: on which days the rule applies.
class CadenceChoices extends ConsumerWidget {
  const CadenceChoices({
    super.key,
    required this.form,
    required this.onChanged,
  });

  final RuleForm form;
  final void Function(VoidCallback) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final weekStart = ref.watch(settingsProvider.select((s) => s.weekStart));
    final days = PlanWording.orderedWeekdays([
      for (var i = 1; i <= 7; i++) i,
    ], weekStart);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(AppRadii.cardSmall),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedControl<CadenceKind>(
            segments: [
              Segment(CadenceKind.daily, l10n.cadenceDaily),
              Segment(CadenceKind.weekdays, l10n.cadenceWeekdays),
              Segment(CadenceKind.monthDays, l10n.cadenceMonthDays),
            ],
            selected: form.cadence,
            onChanged: (k) => onChanged(() => form.cadence = k),
          ),
          if (form.cadence == CadenceKind.weekdays) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                for (final (i, d) in days.indexed) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _DayToggle(
                      label: weekdayShortName(
                        l10n.weekdayShortPattern,
                        l10n.localeName,
                        d,
                      ),
                      semanticLabel: weekdayShortName(
                        'EEEE',
                        l10n.localeName,
                        d,
                      ),
                      selected: form.weekdays.contains(d),
                      onTap: () => onChanged(() {
                        form.weekdays = form.weekdays.contains(d)
                            ? ({...form.weekdays}..remove(d))
                            : {...form.weekdays, d};
                      }),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (form.cadence == CadenceKind.monthDays) ...[
            const SizedBox(height: AppSpacing.sm),
            InkWell(
              onTap: () => _showMonthDays(context, form, onChanged),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        form.monthDays.isEmpty
                            ? l10n.cadenceMonthDaysNone
                            : l10n.cadencePhrase(
                                form.buildCadence(),
                                ref.digits,
                                weekStart,
                              ),
                        style: TextStyle(fontSize: 14, color: c.inkSoft),
                      ),
                    ),
                    DirectionalChevron(color: c.muted, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semanticLabel,
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.primary : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
          side: BorderSide(color: selected ? c.primary : c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : null,
                  color: selected
                      ? Theme.of(context).colorScheme.onPrimary
                      : c.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showMonthDays(
  BuildContext context,
  RuleForm form,
  void Function(VoidCallback) onChanged,
) => showAppSheet<void>(
  context,
  builder: (context) => _MonthDaysSheet(form: form, onChanged: onChanged),
);

class _MonthDaysSheet extends ConsumerStatefulWidget {
  const _MonthDaysSheet({required this.form, required this.onChanged});

  final RuleForm form;
  final void Function(VoidCallback) onChanged;

  @override
  ConsumerState<_MonthDaysSheet> createState() => _MonthDaysSheetState();
}

class _MonthDaysSheetState extends ConsumerState<_MonthDaysSheet> {
  void _change(VoidCallback change) {
    widget.onChanged(change);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final form = widget.form;
    return SheetScaffold(
      title: l10n.cadenceMonthDaysTitle,
      subtitle: Text(l10n.cadenceMonthDaysSubtitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedControl<CalendarSystem>(
            segments: [
              Segment(CalendarSystem.hijri, l10n.calendarHijriName),
              Segment(CalendarSystem.gregorian, l10n.calendarGregorianName),
            ],
            selected: form.monthCalendar,
            onChanged: (cal) => _change(() => form.monthCalendar = cal),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var d = 1; d <= 30; d++)
                SizedBox(
                  width: 44,
                  child: _DayToggle(
                    label: ref.number(d),
                    semanticLabel: ref.number(d),
                    selected: form.monthDays.contains(d),
                    onTap: () => _change(() {
                      form.monthDays = form.monthDays.contains(d)
                          ? ({...form.monthDays}..remove(d))
                          : {...form.monthDays, d};
                    }),
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}
