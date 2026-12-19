import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/router.dart';
import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/formatters.dart';
import '../../shared/widgets/list_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/snack.dart';
import 'plan_draft.dart';
import 'plan_wording.dart';
import 'widgets/plan_sections.dart';
import 'widgets/plan_sheets.dart';
import 'widgets/preview_bars.dart';

/// The Plan tab: summary of the active plan and its editor. Edits stay a
/// draft, previewed over the next 14 days, until saved.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final active = ref.watch(activePlanProvider);
    final plan = ref.watch(editedPlanProvider);
    final dirty = ref.watch(planDirtyProvider);
    final c = context.colors;

    Widget body;
    if (!active.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else if (plan == null) {
      body = const _NoPlan();
    } else {
      body = _Editor(plan: plan);
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 12, 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tabPlan,
                          style: AppTextStyles.screenTitle(context),
                        ),
                        if (plan != null)
                          Text(
                            l10n.planBasedOn(plan.name),
                            style: TextStyle(fontSize: 13, color: c.muted),
                          ),
                      ],
                    ),
                  ),
                  if (plan != null)
                    TextButton(
                      onPressed: () => showPresetSheet(context, hasPlan: true),
                      child: Text(l10n.planPresets),
                    ),
                ],
              ),
            ),
            Expanded(child: body),
            if (dirty) const _SaveBar(),
          ],
        ),
      ),
    );
  }
}

class _Editor extends ConsumerWidget {
  const _Editor({required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.rangeFormatter(context);
    final c = context.colors;
    final track = plan.newTrack;
    final amount = !track.enabled
        ? l10n.planNewOff
        : track.unit == AmountUnit.ayahs
        ? fmt.ayahCount(track.value)
        : fmt.pageCount(track.value.toDouble());

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
      children: [
        PlanSection(
          top: AppSpacing.sm,
          header: SectionHeader(title: l10n.planSummaryTitle),
          child: PlanSummaryCard(plan: plan),
        ),
        PlanSection(
          header: SectionHeader(
            title: l10n.planNewTitle,
            subtitle: l10n.planNewSubtitle,
          ),
          child: ListCard(
            children: [
              ListRow(
                title: l10n.planNewAmount,
                value: amount,
                onTap: () => showNewTrackSheet(context, track),
              ),
            ],
          ),
        ),
        PlanSection(
          header: SectionHeader(
            title: l10n.planRulesTitle,
            subtitle: l10n.planRulesSubtitle,
            info: l10n.planRulesInfo,
          ),
          child: RulesCard(plan: plan),
        ),
        PlanSection(
          header: SectionHeader(
            title: l10n.planPreviewTitle(ref.number(14)),
            subtitle: l10n.planPreviewSubtitle,
          ),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surface,
              border: Border.all(color: c.line),
              borderRadius: BorderRadius.circular(AppRadii.cardSmall),
            ),
            child: PreviewBars(days: ref.watch(planPreviewProvider)),
          ),
        ),
        PlanSection(
          header: SectionHeader(
            title: l10n.planMissedTitle,
            subtitle: l10n.planMissedSubtitle,
            info: l10n.planMissedInfo,
          ),
          child: MissedPolicyCard(plan: plan),
        ),
        PlanSection(
          header: SectionHeader(
            title: l10n.restTitle,
            subtitle: l10n.planRestSubtitle,
          ),
          child: RestDaysCard(plan: plan),
        ),
        PlanSection(
          header: SectionHeader(
            title: l10n.planBoundaryTitle,
            subtitle: l10n.planBoundarySubtitle,
          ),
          child: ListCard(
            children: [
              ListRow(
                title: l10n.planBoundaryRow,
                value: l10n.boundaryName(plan.boundary),
                onTap: () => showBoundarySheet(context, plan.boundary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SaveBar extends ConsumerWidget {
  const _SaveBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final draft = ref.read(planDraftProvider.notifier);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 20, 12),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.planUnsaved,
            style: TextStyle(fontSize: 12, color: c.muted, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await draft.save();
                    showSnack(messenger, l10n.planSaved);
                  },
                  child: Text(l10n.planSave),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TextButton(
                onPressed: draft.discard,
                child: Text(l10n.planDiscard),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoPlan extends ConsumerWidget {
  const _NoPlan();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.spa_outlined, color: c.primary, size: 32),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.todayNoPlan,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.todayNoPlanBody,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: c.muted, height: 1.7),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => context.push(AppRoutes.onboarding),
                child: Text(l10n.todaySetUpPlan),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => showPresetSheet(context, hasPlan: false),
                child: Text(l10n.planPickPreset),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
