import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/clock.dart';
import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/plan_text.dart';
import '../../../shared/widgets/choice_card.dart';
import '../../../shared/widgets/quran_text.dart';
import '../onboarding_controller.dart';
import '../widgets/onboarding_page.dart';

/// Step 4: revision preset, with a typical day computed by the engine from
/// the answers so far.
class PresetStep extends ConsumerWidget {
  const PresetStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingProvider);
    final controller = ref.read(onboardingProvider.notifier);

    return OnboardingPage(
      title: l10n.presetTitle,
      subtitle: l10n.presetSubtitle,
      body: [
        for (final preset in PlanPreset.values)
          ChoiceCard(
            radio: true,
            title: l10n.presetName(preset),
            description: l10n.presetDescription(preset, ref.digits),
            selected: draft.preset == preset,
            onTap: () => controller.setPreset(preset),
            footer: draft.preset == preset ? _TypicalDay(preset: preset) : null,
          ),
      ],
      footer: [
        Row(
          children: [
            Expanded(
              child: OnboardingButton(
                label: l10n.onboardingNext,
                onPressed: onNext,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            OutlinedButton(
              // The full rule editor lives in Plan; for now this starts
              // from an empty custom plan.
              onPressed: () => controller.setPreset(PlanPreset.custom),
              style: OutlinedButton.styleFrom(minimumSize: const Size(64, 50)),
              child: Text(l10n.presetCustomize),
            ),
          ],
        ),
      ],
    );
  }
}

class _TypicalDay extends ConsumerWidget {
  const _TypicalDay({required this.preset});

  final PlanPreset preset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.rangeFormatter(context);
    final day = ref
        .watch(onboardingProvider)
        .typicalDay(preset, ref.watch(todayProvider));
    final label = TextStyle(fontSize: 13, color: c.inkSoft);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.primary.withValues(alpha: .2))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            l10n.presetTypicalDay,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.primary,
            ),
          ),
          if (day.tasks.isEmpty)
            Text(
              preset == PlanPreset.custom
                  ? l10n.presetPreviewCustom
                  : l10n.presetPreviewEmpty,
              style: label,
            ),
          for (final task in day.tasks)
            Row(
              children: [
                Text(l10n.trackShort(task.track), style: label),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: QuranText(
                    fmt.ranges(task.ranges, max: 1),
                    // The far side from the label in either direction.
                    textAlign: Directionality.of(context) == TextDirection.rtl
                        ? TextAlign.left
                        : TextAlign.right,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
