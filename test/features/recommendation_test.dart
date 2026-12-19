import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/features/onboarding/recommendation.dart';
import 'package:rasikh_core/rasikh_core.dart';

void main() {
  RecommendedPlan rec(bool? memorizeNew, double pages) =>
      recommendPlan(memorizeNew: memorizeNew, memorizedPages: pages);

  test('memorizing new material gets the starter preset', () {
    expect(rec(true, 0), RecommendedPlan.starter);
    expect(rec(true, 600), RecommendedPlan.starter);
    // Skipped question: the default (memorizing).
    expect(rec(null, 100), RecommendedPlan.starter);
  });

  test('nothing memorized and nothing new: the starter preset', () {
    expect(rec(false, 0), RecommendedPlan.starter);
  });

  test('only revising: by how much is memorized', () {
    expect(rec(false, 3), RecommendedPlan.weeklyKhatm);
    expect(rec(false, 23), RecommendedPlan.weeklyKhatm);
    expect(rec(false, weeklyUpToPages.toDouble()), RecommendedPlan.weeklyKhatm);
    expect(rec(false, weeklyUpToPages + 1), RecommendedPlan.juzPerDay);
    expect(rec(false, 300), RecommendedPlan.juzPerDay);
    expect(
      rec(false, monthlyFromPages.toDouble()),
      RecommendedPlan.monthlyKhatm,
    );
    expect(rec(false, 604), RecommendedPlan.monthlyKhatm);
  });

  test('a juz a day revises everything memorized at 20 pages a day', () {
    final plan = RecommendedPlan.juzPerDay.build(
      id: 'p',
      name: 'n',
      createdAt: LocalDate(2026, 12, 19),
    );
    final rule = plan.rules.single;
    expect(rule.selector, const AllMemorizedSelector());
    expect(rule.sizing, const FixedAmount(20));
    expect(plan.newTrack.enabled, isFalse);
  });
}
