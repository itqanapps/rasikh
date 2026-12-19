import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/clock.dart';
import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/ids.dart';
import '../../../data/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/ranges.dart';
import '../../../shared/widgets/number_stepper.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../plan_draft.dart';
import '../plan_wording.dart';
import '../widgets/plan_sections.dart';
import 'rule_editor_parts.dart';
import 'rule_form.dart';

/// Opens the rule editor for [rule], or for a new rule.
Future<void> openRuleEditor(BuildContext context, {Rule? rule}) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (_) => RuleEditorScreen(rule: rule)));

/// Edits a revision rule in three steps: which material, when, and how much
/// (rotations only). Saving puts the rule into the plan draft.
class RuleEditorScreen extends ConsumerStatefulWidget {
  const RuleEditorScreen({super.key, this.rule});

  /// The rule to edit; null for a new rule.
  final Rule? rule;

  @override
  ConsumerState<RuleEditorScreen> createState() => _RuleEditorScreenState();
}

class _RuleEditorScreenState extends ConsumerState<RuleEditorScreen> {
  late final RuleForm _form = widget.rule == null
      ? RuleForm()
      : RuleForm.of(widget.rule!);
  late final String _newId = newId();

  void _set(VoidCallback change) => setState(change);

  Rule _rule() => _form.build(
    original: widget.rule,
    today: ref.read(todayProvider),
    newId: () => _newId,
  );

  void _save() {
    ref.read(planDraftProvider.notifier).putRule(_rule());
    Navigator.pop(context);
  }

  void _delete() {
    ref.read(planDraftProvider.notifier).removeRule(widget.rule!.id);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.rangeFormatter(context);
    final weekStart = ref.watch(settingsProvider.select((s) => s.weekStart));
    final valid = _form.isValid;
    final rule = valid ? _rule() : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.rule == null ? l10n.ruleNewTitle : l10n.ruleEditTitle,
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
        children: [
          PlanSection(
            header: SectionHeader(
              title: l10n.ruleStepWhat,
              info: l10n.ruleStepWhatInfo,
            ),
            child: SelectorChoices(form: _form, onChanged: _set),
          ),
          PlanSection(
            header: SectionHeader(title: l10n.ruleStepWhen),
            child: CadenceChoices(form: _form, onChanged: _set),
          ),
          if (!_form.selector.isNear)
            PlanSection(
              header: SectionHeader(
                title: l10n.ruleStepHowMuch,
                info: l10n.ruleStepHowMuchInfo,
              ),
              child: _Sizing(form: _form, rule: rule, onChanged: _set),
            ),
        ],
      ),
      // The bar's background reaches the bottom edge; its content stays
      // above the system navigation bar.
      bottomNavigationBar: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (rule != null)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l10n.summaryLabel(
                          l10n.cadencePhrase(
                            rule.cadence,
                            fmt.digits,
                            weekStart,
                          ),
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' ${_ruleSentence(l10n, rule, fmt)}'),
                    ],
                  ),
                  style: const TextStyle(fontSize: 14, height: 1.6),
                )
              else
                Text(
                  l10n.ruleIncomplete,
                  style: TextStyle(fontSize: 14, color: c.muted),
                ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: valid ? _save : null,
                      child: Text(l10n.ruleSave),
                    ),
                  ),
                  if (widget.rule != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    TextButton(
                      onPressed: _delete,
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: Text(l10n.ruleDelete),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _ruleSentence(AppLocalizations l10n, Rule rule, RangeFormatter fmt) {
    if (rule.kind == RuleKind.near) {
      return l10n.sentence(l10n.nearClause(rule.selector, fmt.digits));
    }
    final pool = switch (rule.selector) {
      EstablishedSelector() => l10n.poolEstablishedObject,
      AllMemorizedSelector() => l10n.poolAllObject,
      _ => fmt.ranges((rule.selector as FixedRangeSelector).ranges),
    };
    return l10n.sentence(
      l10n.ruleRotationSentence(
        pool,
        l10n.sizingPhrase(rule.sizing!, fmt.digits, fmt),
      ),
    );
  }
}

/// Step three: cycle length or daily amount, with what it amounts to.
class _Sizing extends ConsumerWidget {
  const _Sizing({
    required this.form,
    required this.rule,
    required this.onChanged,
  });

  final RuleForm form;
  final Rule? rule;
  final void Function(VoidCallback) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final byCycle = form.sizing == SizingKind.cycle;
    final info = rule == null ? null : _firstInfo(ref, rule!);
    final fmt = ref.rangeFormatter(context);

    final String hint;
    if (info == null || info.poolPages <= 0) {
      hint = l10n.ruleSizingEmpty;
    } else if (byCycle) {
      hint = l10n.ruleSizingPerDay(
        fmt.pageCount(info.stepPages),
        fmt.pageCount(info.poolPages),
      );
    } else if (info.cycleLength != null) {
      hint = l10n.ruleSizingCycle(
        info.cycleLength!,
        ref.number(info.cycleLength!),
        fmt.pageCount(info.poolPages),
      );
    } else {
      hint = l10n.ruleSizingEmpty;
    }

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
          SegmentedControl<SizingKind>(
            segments: [
              Segment(SizingKind.cycle, l10n.ruleSizingByCycle),
              Segment(SizingKind.amount, l10n.ruleSizingByAmount),
            ],
            selected: form.sizing,
            onChanged: (s) => onChanged(() => form.sizing = s),
          ),
          const SizedBox(height: AppSpacing.md),
          NumberStepper(
            label: byCycle ? l10n.ruleCycleDays : l10n.rulePagesPerDay,
            value: byCycle ? form.cycleDays : form.pages,
            min: byCycle ? 3 : 1,
            max: byCycle ? 365 : 60,
            onChanged: (v) => onChanged(() {
              if (byCycle) {
                form.cycleDays = v;
              } else {
                form.pages = v;
              }
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: c.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              hint,
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: Color.lerp(c.primary, c.ink, 0.35),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The engine's view of [rule] on its first active day in the next two
  /// weeks, as part of the edited plan.
  FarTaskInfo? _firstInfo(WidgetRef ref, Rule rule) {
    final plan = ref.watch(editedPlanProvider);
    final events = ref.watch(eventsProvider).value;
    if (plan == null || events == null) return null;
    final rules = [
      for (final r in plan.rules)
        if (r.id != rule.id) r,
      rule,
    ];
    final days = projectDays(
      plan.copyWith(rules: rules),
      events,
      ref.watch(todayProvider),
      14,
      hijriOffset: ref.watch(settingsProvider.select((s) => s.hijriOffset)),
    );
    for (final day in days) {
      for (final task in day.tasks) {
        if (task.ruleIds.contains(rule.id) && task.info is FarTaskInfo) {
          return task.info as FarTaskInfo;
        }
      }
    }
    return null;
  }
}

/// Short weekday names in [locale], by ISO weekday.
String weekdayShortName(String pattern, String locale, int weekday) =>
    // 2024-01-01 was a Monday (ISO weekday 1).
    DateFormat(pattern, locale).format(DateTime(2024, 1, weekday));
