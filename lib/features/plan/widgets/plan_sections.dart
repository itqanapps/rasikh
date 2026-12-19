import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/clock.dart';
import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/widgets/list_card.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../../../shared/widgets/track_dot.dart';
import '../plan_draft.dart';
import '../plan_summary.dart';
import '../plan_wording.dart';
import '../rule_editor/rule_editor_screen.dart';
import 'plan_sheets.dart';
import 'rest_date_sheet.dart';

/// The plan in plain language, on a soft primary background.
class PlanSummaryCard extends ConsumerWidget {
  const PlanSummaryCard({super.key, required this.plan, this.stepPages});

  final Plan plan;

  /// Planned pages per day of rotation rules (by rule id); defaults to
  /// those of the plan being edited.
  final Map<String, double>? stepPages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lines = summarizePlan(
      plan,
      l10n,
      ref.rangeFormatter(context),
      weekStart: ref.watch(settingsProvider.select((s) => s.weekStart)),
      stepPages: stepPages ?? ref.watch(rotationStepsProvider),
    );
    final text = Color.lerp(c.primary, c.ink, 0.35)!;
    final style = TextStyle(fontSize: 14, height: 1.7, color: text);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.cardSmall),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lines.isEmpty) Text(l10n.summaryEmpty, style: style),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text.rich(
                TextSpan(
                  children: [
                    if (line.quranLabel)
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: QuranText(
                          line.label,
                          fontSize: 16,
                          bold: true,
                          color: text,
                        ),
                      )
                    else
                      TextSpan(
                        text: line.label,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    TextSpan(text: ' ${line.text}'),
                  ],
                ),
                style: style,
              ),
            ),
        ],
      ),
    );
  }
}

/// The revision rules with add and edit.
class RulesCard extends ConsumerWidget {
  const RulesCard({super.key, required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.rangeFormatter(context);
    final weekStart = ref.watch(settingsProvider.select((s) => s.weekStart));
    return ListCard(
      children: [
        for (final rule in plan.rules)
          ListRow(
            leading: TrackDot(
              rule.kind == RuleKind.near ? Track.near : Track.far,
              size: 10,
            ),
            title: l10n.ruleTitle(rule, fmt),
            titleWidget: rule.selector is FixedRangeSelector
                ? QuranText(l10n.ruleTitle(rule, fmt), fontSize: 17)
                : null,
            subtitle: l10n.ruleSubtitle(rule, fmt, weekStart),
            onTap: () => openRuleEditor(context, rule: rule),
          ),
        ListRow(
          title: l10n.ruleAdd,
          titleColor: c.primary,
          chevron: false,
          leading: Icon(Icons.add, size: 20, color: c.primary),
          onTap: () => openRuleEditor(context),
        ),
      ],
    );
  }
}

/// Missed-day policy as radio rows.
class MissedPolicyCard extends ConsumerWidget {
  const MissedPolicyCard({super.key, required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListCard(
      children: [
        for (final policy in MissedPolicy.values)
          Semantics(
            selected: policy == plan.missedPolicy,
            inMutuallyExclusiveGroup: true,
            child: ListRow(
              leading: RadioDot(selected: policy == plan.missedPolicy),
              title: l10n.missedPolicyName(policy),
              subtitle: l10n.missedPolicyHint(policy),
              chevron: false,
              onTap: () => ref
                  .read(planDraftProvider.notifier)
                  .update((p) => p.copyWith(missedPolicy: policy)),
            ),
          ),
      ],
    );
  }
}

/// A round radio mark.
class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? c.primary : c.separator,
          width: selected ? 6 : 2,
        ),
      ),
    );
  }
}

/// Rest-day entries with their scope; past one-off dates are not listed.
class RestDaysCard extends ConsumerWidget {
  const RestDaysCard({super.key, required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final today = ref.watch(todayProvider);
    final dates = ref.dateFormatter(context);
    final weekStart = ref.watch(settingsProvider.select((s) => s.weekStart));
    final draft = ref.read(planDraftProvider.notifier);
    bool upcoming(RestDay r) => switch (r.kind) {
      DateRest(:final date) => date >= today,
      DateRangeRest(:final to) => to >= today,
      _ => true,
    };

    void change(RestDay rest, RestScope? scope) => draft.update(
      (p) => p.copyWith(
        restDays: [
          for (final r in p.restDays)
            if (r.id != rest.id)
              r
            else if (scope != null)
              RestDay(id: r.id, kind: r.kind, scope: scope),
        ],
      ),
    );

    return ListCard(
      children: [
        for (final rest in plan.restDays.where(upcoming))
          ListRow(
            title: l10n.restKindTitle(
              rest.kind,
              dates.short,
              ref.digits,
              weekStart,
            ),
            subtitle: l10n.restKindRepeat(rest.kind),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 150,
                  child: SegmentedControl<RestScope>(
                    segments: [
                      Segment(RestScope.all, l10n.restScopeAll),
                      Segment(RestScope.newOnly, l10n.restScopeNewOnly),
                    ],
                    selected: rest.scope,
                    dense: true,
                    onChanged: (s) => change(rest, s),
                  ),
                ),
                IconButton(
                  tooltip: l10n.restRemove,
                  icon: Icon(Icons.close, size: 18, color: c.muted),
                  onPressed: () => change(rest, null),
                ),
              ],
            ),
          ),
        ListRow(
          title: l10n.restAdd,
          titleColor: c.primary,
          chevron: false,
          leading: Icon(Icons.add, size: 20, color: c.primary),
          onTap: () => showRestDateSheet(context),
        ),
        ListRow(
          title: l10n.restAddWeekly,
          titleColor: c.primary,
          chevron: false,
          leading: Icon(Icons.event_repeat, size: 20, color: c.primary),
          onTap: () => showRestWeekdaysSheet(context),
        ),
      ],
    );
  }
}

/// Section spacing helper: a header, then its content.
class PlanSection extends StatelessWidget {
  const PlanSection({
    super.key,
    required this.header,
    required this.child,
    this.top = AppSpacing.xl,
  });

  final Widget header;
  final Widget child;

  /// Space above the header.
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: header,
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}
