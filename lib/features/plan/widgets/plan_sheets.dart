import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/ids.dart';
import '../../../data/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/plan_text.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/choice_card.dart';
import '../../../shared/widgets/number_stepper.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../plan_draft.dart';
import '../plan_wording.dart';

/// Edits the daily new-memorization target of the edited plan.
Future<void> showNewTrackSheet(BuildContext context, NewTrack track) =>
    showAppSheet<void>(context, builder: (_) => _NewTrackSheet(track));

class _NewTrackSheet extends ConsumerStatefulWidget {
  const _NewTrackSheet(this.initial);

  final NewTrack initial;

  @override
  ConsumerState<_NewTrackSheet> createState() => _NewTrackSheetState();
}

class _NewTrackSheetState extends ConsumerState<_NewTrackSheet> {
  late bool _enabled = widget.initial.enabled;
  late AmountUnit _unit = widget.initial.unit;
  late int _value = widget.initial.value;

  int get _max => _unit == AmountUnit.ayahs ? 100 : 20;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetScaffold(
      title: l10n.planNewTitle,
      subtitle: Text(l10n.planNewSubtitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.planNewEnabled),
            value: _enabled,
            onChanged: (v) => setState(() => _enabled = v),
          ),
          if (_enabled) ...[
            const SizedBox(height: AppSpacing.sm),
            SegmentedControl<AmountUnit>(
              segments: [
                Segment(AmountUnit.ayahs, l10n.newUnitAyahs),
                Segment(AmountUnit.pages, l10n.newUnitPages),
              ],
              selected: _unit,
              onChanged: (u) => setState(() {
                _unit = u;
                _value = _value.clamp(1, _max);
              }),
            ),
            const SizedBox(height: AppSpacing.md),
            NumberStepper(
              label: l10n.newAmount,
              value: _value,
              min: 1,
              max: _max,
              onChanged: (v) => setState(() => _value = v),
            ),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () {
            ref
                .read(planDraftProvider.notifier)
                .update(
                  (plan) => plan.copyWith(
                    newTrack: NewTrack(
                      enabled: _enabled,
                      unit: _unit,
                      value: _value,
                      startAt: widget.initial.startAt,
                    ),
                  ),
                );
            Navigator.pop(context);
          },
          child: Text(l10n.done),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

/// Picks where rotation portions end.
Future<void> showBoundarySheet(BuildContext context, Boundary current) =>
    showAppSheet<void>(
      context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return Consumer(
          builder: (context, ref, _) => SheetScaffold(
            title: l10n.planBoundaryTitle,
            subtitle: Text(l10n.planBoundarySubtitle),
            body: Column(
              children: [
                for (final b in Boundary.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ChoiceCard(
                      radio: true,
                      title: l10n.boundaryName(b),
                      description: l10n.boundaryHint(b),
                      selected: b == current,
                      onTap: () {
                        ref
                            .read(planDraftProvider.notifier)
                            .update((plan) => plan.copyWith(boundary: b));
                        Navigator.pop(context);
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

/// Lets the user pick a preset. With a plan, the choice replaces its rules
/// after a confirmation (as an unsaved edit); without one, it creates it.
Future<void> showPresetSheet(BuildContext context, {required bool hasPlan}) =>
    showAppSheet<void>(
      context,
      builder: (context) => _PresetSheet(hasPlan: hasPlan),
    );

class _PresetSheet extends ConsumerWidget {
  const _PresetSheet({required this.hasPlan});

  final bool hasPlan;

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    PlanPreset preset,
  ) async {
    final l10n = AppLocalizations.of(context);
    final name = l10n.presetName(preset);
    if (!hasPlan) {
      await createPlanFromPreset(ref, preset, name);
      if (context.mounted) Navigator.pop(context);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.presetConfirmTitle(name)),
        content: Text(l10n.presetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.presetConfirmAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    ref.read(planDraftProvider.notifier).applyPreset(preset, name);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SheetScaffold(
      title: l10n.presetTitle,
      subtitle: Text(hasPlan ? l10n.presetSheetSubtitle : l10n.presetSubtitle),
      body: Column(
        children: [
          for (final preset in PlanPreset.values)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ChoiceCard(
                title: l10n.presetName(preset),
                description: l10n.presetDescription(preset, ref.digits),
                selected: false,
                onTap: () => _pick(context, ref, preset),
              ),
            ),
        ],
      ),
    );
  }
}

/// Toggles weekly rest days of the edited plan.
Future<void> showRestWeekdaysSheet(BuildContext context) =>
    showAppSheet<void>(context, builder: (_) => const _RestWeekdaysSheet());

class _RestWeekdaysSheet extends ConsumerWidget {
  const _RestWeekdaysSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final plan = ref.watch(editedPlanProvider);
    final weekStart = ref.watch(settingsProvider.select((s) => s.weekStart));
    final names = DateFormat('EEEE', l10n.localeName);
    // 2024-01-01 was a Monday (ISO weekday 1).
    String name(int weekday) => names.format(DateTime(2024, 1, weekday));
    final rests = plan?.restDays ?? const <RestDay>[];
    bool isRest(int d) => rests.any((r) => r.kind == WeekdayRest(d));

    void toggle(int d) => ref
        .read(planDraftProvider.notifier)
        .update(
          (plan) => plan.copyWith(
            restDays: isRest(d)
                ? [...plan.restDays.where((r) => r.kind != WeekdayRest(d))]
                : [
                    ...plan.restDays,
                    RestDay(id: newId(), kind: WeekdayRest(d)),
                  ],
          ),
        );

    return SheetScaffold(
      title: l10n.planRestAddTitle,
      subtitle: Text(l10n.planRestAddSubtitle),
      body: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final d in PlanWording.orderedWeekdays([
            for (var i = 1; i <= 7; i++) i,
          ], weekStart))
            FilterChip(
              label: Text(name(d)),
              selected: isRest(d),
              onSelected: (_) => toggle(d),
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
