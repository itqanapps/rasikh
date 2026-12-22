import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/data/database.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/features/onboarding/import_portion.dart';
import 'package:rasikh/features/onboarding/onboarding_draft.dart';
import 'package:rasikh/features/onboarding/recommendation.dart';
import 'package:rasikh/features/onboarding/widgets/juz_grid.dart';
import 'package:rasikh/features/onboarding/widgets/whole_quran_card.dart';
import 'package:rasikh/features/plan/plan_summary.dart';
import 'package:rasikh/l10n/app_localizations_ar.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh/shared/format/ranges.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../data/test_db.dart';
import '../helpers/app.dart';

void main() {
  final allJuz = {
    for (var j = 1; j <= 30; j++) ImportPortion.juz(j): Strength.solid,
  };

  group('draft', () {
    test('every juz is the whole Quran; one juz less is not', () {
      expect(OnboardingDraft(portions: allJuz).wholeQuran, isTrue);
      final missing = {...allJuz}..remove(const ImportPortion.juz(7));
      expect(OnboardingDraft(portions: missing).wholeQuran, isFalse);
      // Surahs cover it too.
      expect(
        OnboardingDraft(
          portions: {
            for (var s = 1; s <= 114; s++)
              ImportPortion.surah(s): Strength.weak,
          },
        ).wholeQuran,
        isTrue,
      );
    });

    test('the whole Quran: new memorization off, a monthly khatm', () {
      // Answered "yes" before picking the whole Quran.
      final draft = OnboardingDraft(
        portions: allJuz,
        memorizeNew: true,
        unit: AmountUnit.pages,
        amount: 1,
        preset: PlanPreset.starter,
      );
      expect(draft.newAnswer, isFalse);
      expect(draft.recommendation, RecommendedPlan.monthlyKhatm);
      final plan = draft.buildPlan(id: 'p', name: '', today: testToday);
      expect(plan.newTrack.enabled, isFalse);
      expect(plan.rules.single.selector, const AllMemorizedSelector());
      expect(plan.rules.single.sizing, const FixedCycle(30));

      // A preset with new memorization is not offered.
      final personal = draft.copyWith(personalize: true);
      expect(personal.presets, OnboardingDraft.revisionPresets);
      expect(personal.chosenPreset, PlanPreset.monthlyKhatm);
      expect(
        personal
            .buildPlan(id: 'p', name: '', today: testToday)
            .newTrack
            .enabled,
        isFalse,
      );

      // No new task on a typical day, for any offered preset.
      for (final preset in draft.presets) {
        expect(
          draft
              .typicalDay(testToday, preset: preset)
              .taskFor(Track.newMemorization),
          isNull,
        );
      }

      // Unselecting a juz brings the earlier answer back.
      final less = draft.copyWith(
        portions: {...allJuz}..remove(const ImportPortion.juz(1)),
      );
      expect(less.newAnswer, isTrue);
      expect(
        less.buildPlan(id: 'p', name: '', today: testToday).newTrack,
        const NewTrack(enabled: true, unit: AmountUnit.pages, value: 1),
      );
    });

    test('summary leaves new memorization out for the whole Quran', () {
      final plan = PlanPreset.starter.build(
        id: 'p',
        name: '',
        createdAt: testToday,
      );
      final l10n = AppLocalizationsAr();
      final fmt = RangeFormatter(l10n, DigitStyle.arabicIndic);
      String text({required bool whole}) =>
          summarizePlan(plan, l10n, fmt, wholeQuran: whole).join('\n');
      expect(text(whole: false), contains('احفظ'));
      expect(text(whole: true), isNot(contains('احفظ')));
    });
  });

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> tapFinder(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  bool cardSelected(WidgetTester tester) =>
      tester.widget<WholeQuranCard>(find.byType(WholeQuranCard)).selected;

  Finder juz(int n) => find.bySemanticsLabel(
    RegExp('^الجزء ${formatInt(n, DigitStyle.arabicIndic)}،'),
  );

  const card = 'أحفظ القرآن كاملًا';
  const newTitle = 'هل تحفظ جديدًا؟';

  group('setup', () {
    testWidgets('the card selects and clears the whole Quran', (tester) async {
      await pumpApp(tester, memoryDatabase());
      await tapText(tester, 'ابدأ الإعداد');

      expect(cardSelected(tester), isFalse);
      await tapText(tester, card);
      expect(cardSelected(tester), isTrue);
      expect(find.text('محدّد: القرآن كاملًا'), findsOneWidget);
      expect(
        tester.widget<JuzGrid>(find.byType(JuzGrid)).selected,
        hasLength(30),
      );

      // Unselecting one juz leaves the rest selected.
      await tapFinder(tester, juz(30));
      expect(cardSelected(tester), isFalse);
      expect(find.text('محدّد: ٢٩ جزءًا'), findsOneWidget);

      // Back to the whole Quran, then cleared.
      await tapText(tester, card);
      expect(cardSelected(tester), isTrue);
      await tapText(tester, card);
      expect(cardSelected(tester), isFalse);
      expect(find.text('لم تحدّد شيئًا بعد'), findsOneWidget);
    });

    testWidgets('every juz picked by hand selects the card', (tester) async {
      await pumpApp(tester, memoryDatabase());
      await tapText(tester, 'ابدأ الإعداد');
      for (var n = 1; n <= 30; n++) {
        await tapFinder(tester, juz(n));
      }
      expect(cardSelected(tester), isTrue);
      expect(find.text('محدّد: القرآن كاملًا'), findsOneWidget);
    });

    testWidgets('the new-memorization step is left out for the whole Quran '
        'and comes back with its answers', (tester) async {
      final db = memoryDatabase();
      await pumpApp(tester, db);
      await tapText(tester, 'ابدأ الإعداد');

      // Juz 30 first, memorizing a page a day.
      await tapFinder(tester, juz(30));
      await tapText(tester, 'التالي');
      await tapText(tester, 'التالي');
      expect(find.text(newTitle), findsOneWidget);
      await tapText(tester, 'نعم');
      await tapText(tester, 'صفحات');
      await tapText(tester, 'التالي');
      expect(find.text('للمبتدئ'), findsOneWidget);

      // Back to the memorized step; the whole Quran skips the step.
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byTooltip('رجوع'));
        await tester.pumpAndSettle();
      }
      await tapText(tester, card);
      await tapText(tester, 'التالي');
      expect(find.text('كيف حال ما تحفظه؟'), findsOneWidget);
      await tapText(tester, 'التالي');
      expect(find.text(newTitle), findsNothing);
      expect(find.text('خطة مقترحة لك'), findsOneWidget);
      expect(find.text('ختمة شهرية'), findsOneWidget);
      expect(
        find.text('لأنك تحفظ القرآن كاملًا: ختمة كل شهر، نحو جزء في اليوم.'),
        findsOneWidget,
      );
      expect(find.textContaining('احفظ'), findsNothing);
      expect(find.textContaining('حفظ جديد'), findsNothing);
      expect(find.text('حفظ جديد', findRichText: true), findsNothing);

      // Unselecting a juz brings the step back, still on a page a day.
      await tester.tap(find.byTooltip('رجوع'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('رجوع'));
      await tester.pumpAndSettle();
      await tapFinder(tester, juz(1));
      await tapText(tester, 'التالي');
      await tapText(tester, 'التالي');
      expect(find.text(newTitle), findsOneWidget);
      expect(find.text('أول ورد'), findsOneWidget);
    });

    testWidgets('setup for the whole Quran saves a revision-only plan', (
      tester,
    ) async {
      final db = memoryDatabase();
      await pumpApp(tester, db);
      await tapText(tester, 'ابدأ الإعداد');
      await tapText(tester, card);
      await tapText(tester, 'التالي');
      await tapText(tester, 'التالي');
      await tapText(tester, 'تخصيص');
      // Only revision presets are offered.
      expect(find.text('للمبتدئ'), findsNothing);
      expect(find.text('ختمة أسبوعية'), findsOneWidget);
      await tapText(tester, 'ختمة أسبوعية');
      await tapText(tester, 'التالي');
      await tapText(tester, 'تخطَّ');
      await tapText(tester, 'تخطَّ');

      final plan = (await PlanRepository(db).active())!;
      expect(plan.name, 'ختمة أسبوعية');
      expect(plan.newTrack.enabled, isFalse);
      final events = (await EventsRepository(db).all()).cast<Imported>();
      expect(events.single.range, Quran.all);
      expect(find.text('حفظ جديد'), findsNothing);
    });
  });

  testWidgets('mark memorized page: the whole Quran at once', (tester) async {
    final db = memoryDatabase();
    await PlanRepository(db).save(
      PlanPreset.monthlyKhatm.build(id: 'p', name: 'م', createdAt: testToday),
    );
    await SettingsRepository(db).set(SettingKeys.onboardingDone, true);
    await pumpApp(tester, db);
    await tapFinder(tester, find.text('التقدّم').last);
    await tapFinder(tester, find.text('تحديد المحفوظ'));

    await tapText(tester, card);
    expect(cardSelected(tester), isTrue);
    expect(find.text('محدّد: القرآن كاملًا'), findsOneWidget);
    await tapText(tester, card);
    expect(find.text('لم تحدّد شيئًا بعد'), findsOneWidget);
    await tapText(tester, card);
    await tapFinder(tester, find.text('حفظ'));

    final imported = (await EventsRepository(
      db,
    ).all()).whereType<Imported>().single;
    expect(imported.range, Quran.all);
  });

  group('whole Quran memorized after setup', () {
    Future<void> seed(AppDatabase db) async {
      // New memorization is still on.
      await PlanRepository(db).save(
        PlanPreset.starter.build(
          id: 'p',
          name: 'للمبتدئ',
          createdAt: LocalDate(2026, 12, 10),
        ),
      );
      await EventsRepository(db).addAll([
        Imported(
          id: 'i',
          date: LocalDate(2026, 12, 10),
          createdAt: DateTime.utc(2026, 12, 10),
          range: AyahRange(1, Quran.surah(113).range.end),
          strength: Strength.solid,
        ),
        Memorized(
          id: 'm',
          date: testToday.addDays(-1),
          createdAt: DateTime.utc(2026, 12, 18),
          range: Quran.surah(114).range,
        ),
      ]);
      await SettingsRepository(db).set(SettingKeys.onboardingDone, true);
    }

    testWidgets('Today has no new-memorization task or option', (tester) async {
      final db = memoryDatabase();
      await seed(db);
      await pumpApp(tester, db);
      expect(find.text('ورد اليوم'), findsOneWidget);
      expect(find.text('حفظ جديد'), findsNothing);
      await tapFinder(tester, find.byTooltip('خيارات اليوم'));
      expect(find.text('راحة كاملة اليوم'), findsOneWidget);
      expect(find.text('بلا حفظ جديد اليوم'), findsNothing);
    });

    testWidgets('Plan shows a calm line and turns new memorization off', (
      tester,
    ) async {
      final db = memoryDatabase();
      await seed(db);
      await pumpApp(tester, db);
      await tapFinder(tester, find.text('الخطة').last);

      expect(
        find.text('أتممت حفظ القرآن، فخطتك الآن للمراجعة.'),
        findsOneWidget,
      );
      expect(find.text('المقدار اليومي المقترح'), findsNothing);
      expect(find.textContaining('احفظ', findRichText: true), findsNothing);

      await tapText(tester, 'إيقاف الحفظ الجديد');
      expect(find.text('إيقاف الحفظ الجديد'), findsNothing);
      await tapFinder(tester, find.text('حفظ التغييرات'));
      final plan = (await PlanRepository(db).active())!;
      expect(plan.newTrack.enabled, isFalse);
    });
  });
}
