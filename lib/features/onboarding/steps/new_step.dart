import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/clock.dart';
import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/widgets/choice_card.dart';
import '../../../shared/widgets/number_stepper.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../onboarding_controller.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/start_point_sheet.dart';

/// Step 3: memorize new material or not; daily amount and where to start
/// (the next unmemorized material is suggested).
class NewStep extends ConsumerWidget {
  const NewStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingProvider);
    final controller = ref.read(onboardingProvider.notifier);
    final c = context.colors;
    final first = draft.memorizeNew == true
        ? draft.firstNewTask(ref.watch(todayProvider))
        : null;

    return OnboardingPage(
      title: l10n.newTitle,
      subtitle: l10n.newSubtitle,
      body: [
        ChoiceCard(
          radio: true,
          title: l10n.newYes,
          description: l10n.newYesHint,
          selected: draft.memorizeNew == true,
          onTap: () => controller.setMemorizeNew(true),
        ),
        ChoiceCard(
          radio: true,
          title: l10n.newNo,
          description: l10n.newNoHint,
          selected: draft.memorizeNew == false,
          onTap: () => controller.setMemorizeNew(false),
        ),
        if (draft.memorizeNew == true) ...[
          const SizedBox(height: AppSpacing.sm),
          SegmentedControl<AmountUnit>(
            segments: [
              Segment(AmountUnit.ayahs, l10n.newUnitAyahs),
              Segment(AmountUnit.pages, l10n.newUnitPages),
            ],
            selected: draft.unit,
            onChanged: controller.setUnit,
          ),
          NumberStepper(
            label: l10n.newAmount,
            value: draft.amount,
            min: 1,
            max: draft.unit == AmountUnit.ayahs ? 50 : 20,
            onChanged: controller.setAmount,
          ),
          if (first != null)
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 4, 8),
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.newStart,
                          style: TextStyle(fontSize: 12, color: c.primary),
                        ),
                        QuranText(
                          ref.rangeFormatter(context).ranges(first.ranges),
                          fontSize: 20,
                          bold: true,
                          color: c.primary,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final start = await showStartPointSheet(
                        context,
                        initial: first.ranges.first,
                      );
                      if (start != null) controller.setStart(start);
                    },
                    style: TextButton.styleFrom(foregroundColor: c.primary),
                    child: Text(l10n.newChangeStart),
                  ),
                ],
              ),
            ),
        ],
      ],
      footer: [OnboardingButton(label: l10n.onboardingNext, onPressed: onNext)],
    );
  }
}
