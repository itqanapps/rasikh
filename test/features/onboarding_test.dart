import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/data/settings_repository.dart';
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

    // Step 2: juz 30, needs revision.
    expect(find.text('ماذا تحفظ من قبل؟'), findsOneWidget);
    await tester.ensureVisible(find.bySemanticsLabel('الجزء ٣٠'));
    await tester.tap(find.bySemanticsLabel('الجزء ٣٠'));
    await tester.pumpAndSettle();
    await tapText(tester, 'يحتاج مراجعة');
    expect(find.text('محدّد: جزء واحد'), findsOneWidget);
    await tapText(tester, 'التالي');

    // Step 3: new memorization, 1 page a day.
    await tapText(tester, 'نعم');
    await tapText(tester, 'صفحات');
    expect(find.text('أول ورد'), findsOneWidget);
    await tapText(tester, 'التالي');

    // Step 4: the starter preset shows a typical day from the engine.
    expect(find.text('يوم نموذجي'), findsOneWidget);
    await tapText(tester, 'التالي');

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

    final events = await EventsRepository(db).all();
    final imported = events.single as Imported;
    expect(imported.range, madaniLayout.unitRange(QuranDivision.juz, 30));
    expect(imported.strength, Strength.weak);
    expect(imported.date, testToday);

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

  testWidgets('language choice switches the UI to English', (tester) async {
    await pumpApp(tester, memoryDatabase());
    await tapText(tester, 'English');
    expect(find.text('Get started'), findsOneWidget);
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
}
