import 'package:rasikh_core/rasikh_core.dart';

/// The plan setup recommends from the answers.
enum RecommendedPlan {
  /// The starter preset: new memorization with near and far revision.
  starter,

  /// Everything memorized once a week.
  weeklyKhatm,

  /// Everything memorized at about one juz (20 pages) a day.
  juzPerDay,

  /// Everything memorized once a month.
  monthlyKhatm;

  /// The preset it is built from (and preselected under "Personalize").
  PlanPreset get preset => switch (this) {
    starter => PlanPreset.starter,
    weeklyKhatm => PlanPreset.weeklyKhatm,
    juzPerDay || monthlyKhatm => PlanPreset.monthlyKhatm,
  };

  /// Builds the plan.
  Plan build({
    required String id,
    required String name,
    required LocalDate createdAt,
  }) {
    final plan = preset.build(id: id, name: name, createdAt: createdAt);
    if (this != juzPerDay) return plan;
    final rotation = plan.rules.single;
    return plan.copyWith(
      rules: [
        Rule(
          id: rotation.id,
          selector: rotation.selector,
          cadence: rotation.cadence,
          sizing: const FixedAmount(pagesPerJuz),
          createdAt: rotation.createdAt,
        ),
      ],
    );
  }
}

/// About one juz, in pages.
const pagesPerJuz = 20;

/// Up to this many pages (7 juz), revising everything once a week stays at
/// or below a juz a day.
const weeklyUpToPages = 7 * pagesPerJuz;

/// From this many pages (28 juz), a juz a day is close to a monthly khatm.
const monthlyFromPages = 28 * pagesPerJuz;

/// The plan to recommend for the setup answers:
/// - memorizing new material (or the question skipped), or nothing
///   memorized yet: the starter preset;
/// - only revising, up to 7 juz: everything once a week (at most about a
///   juz a day; a few pages a day for a little material);
/// - only revising, 7 to 28 juz: about a juz a day, so the cycle lasts as
///   many days as there are juz;
/// - only revising, 28 juz or more: a monthly khatm (about a juz a day).
RecommendedPlan recommendPlan({
  required bool? memorizeNew,
  required double memorizedPages,
}) {
  if (memorizeNew != false || memorizedPages <= 0) {
    return RecommendedPlan.starter;
  }
  if (memorizedPages <= weeklyUpToPages) return RecommendedPlan.weeklyKhatm;
  if (memorizedPages < monthlyFromPages) return RecommendedPlan.juzPerDay;
  return RecommendedPlan.monthlyKhatm;
}
