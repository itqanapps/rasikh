import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/clock.dart';
import '../../data/ids.dart';
import '../../data/providers.dart';
import 'rest_merge.dart';

/// Unsaved edits of the plan. Null while there are none; the Plan tab then
/// shows the active plan. Edits are previewed, then saved together.
final planDraftProvider = NotifierProvider<PlanDraft, Plan?>(PlanDraft.new);

/// The plan as currently edited: the draft (with one-off rest days set
/// elsewhere meanwhile merged in), or the active plan.
final editedPlanProvider = Provider<Plan?>((ref) {
  final draft = ref.watch(planDraftProvider);
  final active = ref.watch(activePlanProvider).value;
  if (draft == null) return active;
  return ref.read(planDraftProvider.notifier)._merged(draft, active);
});

/// Whether the edited plan differs from the saved one.
final planDirtyProvider = Provider<bool>((ref) {
  final active = ref.watch(activePlanProvider).value;
  return ref.watch(planDraftProvider) != null &&
      ref.watch(editedPlanProvider) != active;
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
  /// The active plan as it was when the draft started (or was last merged
  /// with it), to tell edits made elsewhere from edits made in the draft.
  Plan? _base;

  @override
  Plan? build() => null;

  Plan _merged(Plan draft, Plan? active) {
    final base = _base;
    if (base == null || active == null) return draft;
    return mergeDateRests(base: base, active: active, draft: draft);
  }

  /// The draft with changes made elsewhere merged in, which becomes the new
  /// starting point; null without a draft.
  Plan? _rebased() {
    final draft = state;
    if (draft == null) return null;
    final active = ref.read(activePlanProvider).value;
    final merged = _merged(draft, active);
    if (active != null && active.id == _base?.id) _base = active;
    return merged;
  }

  /// Applies [change] to the edited plan.
  void update(Plan Function(Plan plan) change) {
    final active = ref.read(activePlanProvider).value;
    final plan = _rebased() ?? active;
    if (plan == null) return;
    if (state == null) _base = active;
    state = change(plan);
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

  void discard() {
    _base = null;
    state = null;
  }

  /// Saves the edited plan (activating it if it is a new plan) and clears
  /// the draft. Changes apply from today; past events are untouched.
  /// One-off rest days set elsewhere since the draft started are kept.
  Future<void> save() async {
    final plan = _rebased();
    if (plan == null) return;
    final repo = ref.read(planRepositoryProvider);
    final active = ref.read(activePlanProvider).value;
    if (plan != active) {
      await repo.save(plan);
      if (active != null && active.id != plan.id) await repo.setActive(plan.id);
    }
    _base = null;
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
