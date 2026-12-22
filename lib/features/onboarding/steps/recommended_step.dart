import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/clock.dart';
import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/widgets/plan_sections.dart';
import '../onboarding_controller.dart';
import '../recommendation.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/typical_day.dart';

/// The name of a recommended plan.
String recommendedPlanName(AppLocalizations l10n, RecommendedPlan plan) =>
    switch (plan) {
      RecommendedPlan.starter => l10n.presetStarter,
      RecommendedPlan.weeklyKhatm => l10n.presetWeekly,
      RecommendedPlan.juzPerDay => l10n.planJuzPerDay,
      RecommendedPlan.monthlyKhatm => l10n.presetMonthly,
    };

/// One plan built from the answers so far, in plain language with a
/// typical day. "Use this plan" is the quick path; "Personalize" leads to
/// the preset cards.
class RecommendedStep extends ConsumerWidget {
  const RecommendedStep({
    super.key,
    required this.onUse,
    required this.onPersonalize,
  });

  final VoidCallback onUse;
  final VoidCallback onPersonalize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final draft = ref.watch(onboardingProvider).copyWith(personalize: false);
    final today = ref.watch(todayProvider);
    final recommendation = draft.recommendation;
    final plan = draft.buildPlan(id: 'preview', name: '', today: today);
    final day = draft.typicalDay(today);

    return OnboardingPage(
      title: l10n.recommendedTitle,
      subtitle: l10n.recommendedSubtitle,
      body: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: c.primary, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Text(
                recommendedPlanName(l10n, recommendation),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                draft.memorizeNew == false && draft.portions.isEmpty
                    ? l10n.recommendedWhyNothing
                    : draft.wholeQuran
                    ? l10n.recommendedWhyHafiz
                    : _why(l10n, recommendation),
                style: TextStyle(fontSize: 13, color: c.muted, height: 1.6),
              ),
              PlanSummaryCard(
                plan: plan,
                stepPages: {
                  for (final t in day.tasks)
                    if (t.track == Track.far)
                      for (final id in t.ruleIds) id: t.pages,
                },
              ),
              TypicalDay(day: day, emptyText: l10n.presetPreviewEmpty),
            ],
          ),
        ),
        Text(
          l10n.recommendedLater,
          style: TextStyle(fontSize: 13, color: c.muted, height: 1.6),
        ),
      ],
      footer: [
        OnboardingButton(label: l10n.recommendedUse, onPressed: onUse),
        OutlinedButton(
          onPressed: onPersonalize,
          style: OutlinedButton.styleFrom(minimumSize: const Size(64, 50)),
          child: Text(l10n.recommendedPersonalize),
        ),
      ],
    );
  }

  static String _why(AppLocalizations l10n, RecommendedPlan plan) =>
      switch (plan) {
        RecommendedPlan.starter => l10n.recommendedWhyStarter,
        RecommendedPlan.weeklyKhatm => l10n.recommendedWhyWeekly,
        RecommendedPlan.juzPerDay => l10n.recommendedWhyJuz,
        RecommendedPlan.monthlyKhatm => l10n.recommendedWhyMonthly,
      };
}
