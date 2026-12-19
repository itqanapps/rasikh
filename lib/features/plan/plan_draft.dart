import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/clock.dart';
import '../../data/ids.dart';
import '../../data/providers.dart';

/// Unsaved edits of the plan. Null while there are none; the Plan tab then
/// shows the active plan. Edits are previewed, then saved together.
final planDraftProvider = NotifierProvider<PlanDraft, Plan?>(PlanDraft.new);

/// The plan as currently edited: the draft, or the active plan.
final editedPlanProvider = Provider<Plan?>(
  (ref) => ref.watch(planDraftProvider) ?? ref.watch(activePlanProvider).value,
);

/// Whether the edited plan differs from the saved one.
final planDirtyProvider = Provider<bool>((ref) {
  final draft = ref.watch(planDraftProvider);
  return draft != null && draft != ref.watch(activePlanProvider).value;
});

/// The next 14 days of the edited plan, assuming suggestions are done.
final planPreviewProvider = Provider<List<DayPlan>>((ref) {
  final plan = ref.watch(editedPlanProvider);
  final events = ref.watch(eventsProvider).value;
  if (plan == null || events == null) return const [];
  return projectDays(
    plan,
    events,
    ref.watch(todayProvider),
    14,
    hijriOffset: ref.watch(settingsProvider.select((s) => s.hijriOffset)),
  );
});

/// Planned pages per day of each rotation rule in the preview, by rule id.
final rotationStepsProvider = Provider<Map<String, double>>((ref) {
  final steps = <String, double>{};
  for (final day in ref.watch(planPreviewProvider)) {
    for (final task in day.tasks) {
      if (task.info case FarTaskInfo(:final stepPages)) {
        steps.putIfAbsent(task.ruleIds.single, () => stepPages);
      }
    }
  }
  return steps;
});

class PlanDraft extends Notifier<Plan?> {
  @override
  Plan? build() => null;

  /// Applies [change] to the edited plan.
  void update(Plan Function(Plan plan) change) {
    final plan = state ?? ref.read(activePlanProvider).value;
    if (plan != null) state = change(plan);
  }

  /// Adds [rule], or replaces the rule with the same id.
  void putRule(Rule rule) => update((plan) {
    final rules = [...plan.rules];
    final i = rules.indexWhere((r) => r.id == rule.id);
    if (i < 0) {
      rules.add(rule);
    } else {
      rules[i] = rule;
    }
    return plan.copyWith(rules: rules);
  });

  void removeRule(String id) => update(
    (plan) => plan.copyWith(rules: [...plan.rules.where((r) => r.id != id)]),
  );

  /// Makes [date] a one-off rest day with [scope]; an entry already set for
  /// that date keeps its id and gets the new scope.
  void putDateRest(LocalDate date, RestScope scope) => update((plan) {
    final kind = DateRest(date);
    final existing = plan.restDays.where((r) => r.kind == kind).firstOrNull;
    final rest = RestDay(id: existing?.id ?? newId(), kind: kind, scope: scope);
    return plan.copyWith(
      restDays: existing == null
          ? [...plan.restDays, rest]
          : [
              for (final r in plan.restDays)
                if (r.kind != kind) r else if (r == existing) rest,
            ],
    );
  });

  /// Replaces the edited plan with a fresh one from [preset], keeping the
  /// user's rest days, missed-day policy, boundary and start point.
  void applyPreset(PlanPreset preset, String name) => update((plan) {
    final fresh = preset.build(
      id: newId(),
      name: name,
      createdAt: ref.read(todayProvider),
    );
    final startAt = plan.newTrack.startAt;
    final track = fresh.newTrack;
    return fresh.copyWith(
      newTrack: NewTrack(
        enabled: track.enabled,
        unit: track.unit,
        value: track.value,
        startAt: startAt,
      ),
      restDays: plan.restDays,
      missedPolicy: plan.missedPolicy,
      boundary: plan.boundary,
    );
  });

  void discard() => state = null;

  /// Saves the edited plan (activating it if it is a new plan) and clears
  /// the draft. Changes apply from today; past events are untouched.
  Future<void> save() async {
    final plan = state;
    if (plan == null) return;
    final repo = ref.read(planRepositoryProvider);
    final active = ref.read(activePlanProvider).value;
    if (plan != active) {
      await repo.save(plan);
      if (active != null && active.id != plan.id) await repo.setActive(plan.id);
    }
    state = null;
  }
}

/// Creates and activates a plan from [preset] when there is none yet.
Future<void> createPlanFromPreset(
  WidgetRef ref,
  PlanPreset preset,
  String name,
) => ref
    .read(planRepositoryProvider)
    .save(
      preset.build(id: newId(), name: name, createdAt: ref.read(todayProvider)),
    );
