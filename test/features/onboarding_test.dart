import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../data/test_db.dart';
import '../helpers/app.dart';

void main() {
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('setup creates the plan and imported events, then shows Today', (
    tester,
  ) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);

    await tapText(tester, 'ابدأ الإعداد');

    // Step 2: juz 30 and surah al-Mulk, found by name.
    expect(find.text('ماذا تحفظ من قبل؟'), findsOneWidget);
    final juz30 = find.bySemanticsLabel('الجزء ٣٠، يبدأ بسورة النبأ');
    await tester.ensureVisible(juz30);
    await tester.tap(juz30);
    await tester.pumpAndSettle();
    await tapText(tester, 'بالسور');
    await tester.enterText(find.byType(TextField), 'ملك');
    await tester.pumpAndSettle();
    await tapText(tester, 'الملك');
    expect(find.text('محدّد: جزء واحد، سورة واحدة'), findsOneWidget);
    await tapText(tester, 'التالي');

    // Step 2b: all need revision, then juz 30 (listed last) is solid.
    expect(find.text('متقن: ٢، يحتاج مراجعة: ٠'), findsOneWidget);
    await tester.tap(find.text('يحتاج مراجعة').first);
    await tester.pumpAndSettle();
    expect(find.text('متقن: ٠، يحتاج مراجعة: ٢'), findsOneWidget);
    await tester.tap(find.text('متقن').last);
    await tester.pumpAndSettle();
    expect(find.text('متقن: ١، يحتاج مراجعة: ١'), findsOneWidget);
    await tapText(tester, 'التالي');

    // Step 3: new memorization, 1 page a day.
    await tapText(tester, 'نعم');
    await tapText(tester, 'صفحات');
    expect(find.text('أول ورد'), findsOneWidget);
    await tapText(tester, 'التالي');

    // Step 4: the recommended plan (starter) with a typical day from the
    // engine; using it skips the preset cards.
    expect(find.text('خطة مقترحة لك'), findsOneWidget);
    expect(find.text('للمبتدئ'), findsOneWidget);
    expect(find.text('يوم نموذجي'), findsOneWidget);
    // The card is titled by the plan name; no Plan-page summary title.
    expect(find.text('خطتك باختصار'), findsNothing);
    await tapText(tester, 'اعتماد هذه الخطة');

    // Step 5: Friday off.
    await tapText(tester, 'الجمعة');
    await tapText(tester, 'التالي');

    // Step 6: reminder off.
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tapText(tester, 'ابدأ');

    expect(find.text('ورد اليوم'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    final plan = (await PlanRepository(db).active())!;
    expect(plan.name, 'للمبتدئ');
    expect(plan.createdAt, testToday);
    expect(
      plan.newTrack,
      const NewTrack(enabled: true, unit: AmountUnit.pages, value: 1),
    );
    expect(plan.rules, hasLength(3));
    expect(plan.restDays.single.kind, const WeekdayRest(DateTime.friday));

    final events = (await EventsRepository(db).all()).cast<Imported>();
    expect(events.map((e) => (e.range, e.strength)), [
      (Quran.surah(67).range, Strength.weak),
      (madaniLayout.unitRange(QuranDivision.juz, 30), Strength.solid),
    ]);
    expect(events.first.date, testToday);

    final settings = await SettingsRepository(db).load();
    expect(settings.onboardingDone, isTrue);
    expect(settings.notificationsEnabled, isFalse);
  });

  testWidgets('every step can be skipped', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tapText(tester, 'ابدأ الإعداد');
    for (var i = 0; i < 5; i++) {
      await tapText(tester, 'تخطَّ');
    }
    // Nothing was marked, so the strength step was left out.
    expect(find.text('ورد اليوم'), findsOneWidget);
    final plan = (await PlanRepository(db).active())!;
    expect(plan.rules, hasLength(3));
    expect(await EventsRepository(db).all(), isEmpty);
  });

  testWidgets('skipping setup creates no plan', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tapText(tester, 'تخطَّ الإعداد');

    expect(find.text('لا خطة بعد'), findsOneWidget);
    expect(await PlanRepository(db).active(), isNull);

    // Setup can be opened again from Today.
    await tapText(tester, 'إعداد الخطة');
    expect(find.text('ابدأ الإعداد'), findsOneWidget);
  });

  testWidgets('language choice switches the UI and digits', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tapText(tester, 'English');
    expect(find.text('Get started'), findsOneWidget);
    var s = await SettingsRepository(db).load();
    expect(s.language, AppLanguage.en);
    expect(s.digits, DigitStyle.western);

    // A digit style chosen by hand is kept when the same language is
    // picked again.
    await SettingsRepository(db)
        .set(SettingKeys.digits, DigitStyle.arabicIndic);
    await tapText(tester, 'English');
    expect(
      (await SettingsRepository(db).load()).digits,
      DigitStyle.arabicIndic,
    );

    await tapText(tester, 'العربية');
    s = await SettingsRepository(db).load();
    expect(s.language, AppLanguage.ar);
    expect(s.digits, DigitStyle.arabicIndic);
  });

  testWidgets('language options keep their sides when the direction changes', (
    tester,
  ) async {
    await pumpApp(tester, memoryDatabase());
    double centerX(String text) => tester.getCenter(find.text(text)).dx;

    // Arabic UI (right to left): Arabic on the right.
    expect(centerX('العربية'), greaterThan(centerX('English')));
    final arabicX = centerX('العربية');
    final englishX = centerX('English');

    await tapText(tester, 'English');
    expect(find.text('Get started'), findsOneWidget);

    // English UI (left to right): the options did not swap.
    expect(centerX('العربية'), arabicX);
    expect(centerX('English'), englishX);
  });

  testWidgets('only revising a little: a weekly khatm is recommended', (
    tester,
  ) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tapText(tester, 'ابدأ الإعداد');
    final juz30 = find.bySemanticsLabel('الجزء ٣٠، يبدأ بسورة النبأ');
    await tester.ensureVisible(juz30);
    await tester.tap(juz30);
    await tester.pumpAndSettle();
    await tapText(tester, 'التالي');
    await tapText(tester, 'التالي');
    await tapText(tester, 'ليس الآن');
    await tapText(tester, 'التالي');

    expect(find.text('ختمة أسبوعية'), findsOneWidget);
    await tapText(tester, 'اعتماد هذه الخطة');
    await tapText(tester, 'تخطَّ');
    await tapText(tester, 'تخطَّ');

    final plan = (await PlanRepository(db).active())!;
    expect(plan.name, 'ختمة أسبوعية');
    expect(plan.newTrack.enabled, isFalse);
    expect(plan.rules.single.sizing, const FixedCycle(7));
  });

  testWidgets('personalize leads to the preset cards', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tapText(tester, 'ابدأ الإعداد');
    await tapText(tester, 'تخطَّ');
    await tapText(tester, 'تخطَّ');
    await tapText(tester, 'تخصيص');

    // The recommended preset is preselected; pick another one. Custom is
    // one of the cards, with no separate button for it.
    expect(find.text('كيف تحب أن تراجع؟'), findsOneWidget);
    expect(find.text('تخصيص'), findsNothing);
    await tapText(tester, 'مخصّص');
    expect(find.text('تخصيص'), findsNothing);
    await tapText(tester, 'ختمة شهرية');
    await tapText(tester, 'التالي');
    await tapText(tester, 'تخطَّ');
    await tapText(tester, 'تخطَّ');

    final plan = (await PlanRepository(db).active())!;
    expect(plan.name, 'ختمة شهرية');
  });
}
