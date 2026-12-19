import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../data/test_db.dart';
import '../helpers/app.dart';
import 'today_fixture.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openPlan(WidgetTester tester) =>
      tap(tester, find.text('الخطة').last);

  Finder rich(String text) => find.text(text, findRichText: true);

  testWidgets('summarizes the plan in plain language', (tester) async {
    final db = memoryDatabase();
    await seedStarter(
      db,
      restDays: [const RestDay(id: 'r', kind: WeekdayRest(DateTime.monday))],
    );
    await pumpApp(tester, db);
    await openPlan(tester);

    expect(find.text('مبنية على «للمبتدئ»'), findsOneWidget);
    // The summary box has its own section title, above it.
    expect(find.text('خطتك باختصار'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('خطتك باختصار')).dy,
      lessThan(tester.getTopLeft(rich('كل اثنين: راحة.')).dy),
    );
    expect(
      rich('كل يوم: احفظ نحو ٥ آيات، وراجع ما حفظته في آخر ٣ أيام حفظ.'),
      findsOneWidget,
    );
    expect(rich('كل جمعة: راجع ما حفظته في آخر ٧ أيام.'), findsOneWidget);
    expect(
      rich('الباقي: مرة كل ٣٠ يومًا، نحو صفحة واحدة يوميًا.'),
      findsOneWidget,
    );
    expect(rich('كل اثنين: راحة.'), findsOneWidget);
    expect(find.text('آخر ٣ أيام حفظ'), findsOneWidget);
    expect(find.text('كل جمعة، مراجعة قريبة'), findsOneWidget);
    expect(find.text('دورة كل ٣٠ يومًا'), findsOneWidget);
  });

  testWidgets('summary in English', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await SettingsRepository(db).set(SettingKeys.language, AppLanguage.en);
    await pumpApp(tester, db);
    await tap(tester, find.text('Plan'));
    expect(find.text('Your plan at a glance'), findsOneWidget);
    expect(
      rich(
        'Every day: memorize about ٥ ayahs, and revise what you memorized '
        'in the last ٣ memorization days.',
      ),
      findsOneWidget,
    );
    expect(find.text('Last ٣ memorization days'), findsOneWidget);
  });

  testWidgets('rule editor adds a rule, preview shows it, save persists', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openPlan(tester);

    await tap(tester, find.text('إضافة قاعدة'));
    expect(find.text('قاعدة جديدة'), findsOneWidget);
    await tap(tester, find.text('كل ما حفظته'));
    await tap(tester, find.text('أيام الأسبوع'));
    await tap(tester, find.text('مقدار يومي'));
    expect(
      rich('كل جمعة: راجع كل ما حفظته بالتناوب، ٢٠ صفحة في كل يوم مراجعة.'),
      findsOneWidget,
    );
    expect(find.textContaining('في المجموعة'), findsOneWidget);
    await tap(tester, find.text('حفظ القاعدة'));

    // Back on the plan: the new rule, the preview and the save bar.
    expect(find.text('كل ما حفظته'), findsOneWidget);
    expect(find.text('٢٠ صفحة في كل يوم مراجعة، كل جمعة'), findsOneWidget);
    await tester.ensureVisible(find.text('معاينة ١٤ يومًا'));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.label ==
                'الجمعة ١٦ رجب: حفظ ٠٫٥ صفحة، قريبة ٤٫٥ صفحة، '
                    'بعيدة ٠٫٥ صفحة، بعيدة ٢٠ صفحة',
      ),
      findsOneWidget,
    );
    expect(find.text('حفظ التغييرات'), findsOneWidget);
    expect((await PlanRepository(db).active())!.rules, hasLength(3));

    await tap(tester, find.text('حفظ التغييرات'));
    final rules = (await PlanRepository(db).active())!.rules;
    expect(rules, hasLength(4));
    final rule = rules.last;
    expect(rule.selector, const AllMemorizedSelector());
    expect(rule.cadence, const WeekdaysCadence({DateTime.friday}));
    expect(rule.sizing, const FixedAmount(20));
    expect(rule.createdAt, testToday);
    expect(find.text('حفظ التغييرات'), findsNothing);
  });

  testWidgets('edits and deletes a rule; discard restores', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openPlan(tester);

    await tap(tester, find.text('دورة كل ٣٠ يومًا'));
    expect(find.text('قاعدة مراجعة'), findsOneWidget);
    await tap(tester, find.text('حذف'));
    expect(find.text('دورة كل ٣٠ يومًا'), findsNothing);
    await tap(tester, find.text('تجاهل'));
    expect(find.text('دورة كل ٣٠ يومًا'), findsOneWidget);

    await tap(tester, find.text('آخر ٣ أيام حفظ'));
    await tap(tester, find.bySemanticsLabel('زيادة').first);
    await tap(tester, find.text('حفظ القاعدة'));
    await tap(tester, find.text('حفظ التغييرات'));
    final near = (await PlanRepository(db).active())!.rules.first;
    expect(near.id, 'p.near');
    expect(near.selector, const MemDaysSelector(4));
  });

  testWidgets('new memorization, missed policy, rest scope and boundary', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(
      db,
      restDays: [const RestDay(id: 'r', kind: WeekdayRest(DateTime.monday))],
    );
    await pumpApp(tester, db);
    await openPlan(tester);

    await tap(tester, find.text('المقدار اليومي المقترح'));
    await tap(tester, find.text('صفحات'));
    await tap(tester, find.text('تم').last);
    await tap(tester, find.text('وزّع على بقية الدورة'));
    await tap(tester, find.text('الحفظ فقط'));
    await tap(tester, find.text('أنهِ المقطع عند'));
    await tap(tester, find.text('نهاية الصفحة'));
    await tap(tester, find.text('حفظ التغييرات'));

    final plan = (await PlanRepository(db).active())!;
    expect(plan.newTrack.unit, AmountUnit.pages);
    expect(plan.missedPolicy, MissedPolicy.spread);
    expect(plan.restDays.single.scope, RestScope.newOnly);
    expect(plan.boundary, Boundary.page);
  });

  testWidgets('adds a one-off rest day through the draft', (tester) async {
    final db = memoryDatabase();
    final tomorrow = testToday.addDays(1);
    await seedStarter(
      db,
      restDays: [const RestDay(id: 'r', kind: WeekdayRest(DateTime.monday))],
    );
    await pumpApp(tester, db);
    await openPlan(tester);

    // Defaults to tomorrow, everything paused.
    await tester.scrollUntilVisible(
      find.text('إضافة يوم راحة'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.text('إضافة يوم راحة'));
    expect(find.text('يوم راحة'), findsOneWidget);
    await tap(tester, find.text('إضافة').last);
    expect(find.text('حفظ التغييرات'), findsOneWidget);
    expect((await PlanRepository(db).active())!.restDays, hasLength(1));

    // The same date again only changes its scope; the date picker opens
    // from the sheet.
    await tap(tester, find.text('إضافة يوم راحة'));
    await tap(
      tester,
      find.widgetWithIcon(OutlinedButton, Icons.calendar_today_outlined),
    );
    final picker = find.byType(DatePickerDialog);
    expect(picker, findsOneWidget);
    // Cancel keeps the chosen date.
    await tap(
      tester,
      find.descendant(of: picker, matching: find.byType(TextButton)).first,
    );
    expect(picker, findsNothing);
    await tap(tester, find.text('الحفظ فقط').last);
    await tap(tester, find.text('إضافة').last);
    await tap(tester, find.text('حفظ التغييرات'));

    final rests = (await PlanRepository(db).active())!.restDays;
    expect(rests, hasLength(2));
    expect(rests.last.kind, DateRest(tomorrow));
    expect(rests.last.scope, RestScope.newOnly);
  });

  testWidgets('saving a draft keeps a rest day set on Today meanwhile', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(
      db,
      restDays: [
        const RestDay(id: 'r', kind: WeekdayRest(DateTime.monday)),
        RestDay(id: 'old', kind: DateRest(testToday.addDays(5))),
      ],
    );
    await pumpApp(tester, db);
    await openPlan(tester);
    await tap(tester, find.text('وزّع على بقية الدورة'));

    // While the draft is open: rest today from Today's menu.
    await tap(tester, find.text('اليوم').last);
    await tap(tester, find.byTooltip('خيارات اليوم'));
    await tap(tester, find.text('راحة كاملة اليوم'));
    await openPlan(tester);

    // The draft shows it too; removing another one-off date in the draft
    // still removes it.
    await tester.scrollUntilVisible(
      find.text('إضافة يوم راحة'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.byTooltip('إزالة يوم الراحة').at(1));
    await tap(tester, find.text('حفظ التغييرات'));

    final plan = (await PlanRepository(db).active())!;
    expect(plan.missedPolicy, MissedPolicy.spread);
    expect(
      [for (final r in plan.restDays) r.kind],
      [const WeekdayRest(DateTime.monday), DateRest(testToday)],
    );
  });

  testWidgets('changing the preset asks first and keeps rest days', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(
      db,
      restDays: [const RestDay(id: 'r', kind: WeekdayRest(DateTime.monday))],
    );
    await pumpApp(tester, db);
    await openPlan(tester);

    await tap(tester, find.text('القوالب'));
    await tap(tester, find.text('ختمة شهرية'));
    expect(find.text('التبديل إلى «ختمة شهرية»؟'), findsOneWidget);
    await tap(tester, find.text('استبدال'));
    expect(
      rich('كل المحفوظ: مرة كل ٣٠ يومًا، نحو صفحة واحدة يوميًا.'),
      findsOneWidget,
    );
    await tap(tester, find.text('حفظ التغييرات'));

    final plan = (await PlanRepository(db).active())!;
    expect(plan.id, isNot('p'));
    expect(plan.name, 'ختمة شهرية');
    expect(plan.newTrack.enabled, isFalse);
    expect(plan.rules.single.selector, const AllMemorizedSelector());
    expect(plan.restDays.single.kind, const WeekdayRest(DateTime.monday));
    expect(await PlanRepository(db).all(), hasLength(2));
  });

  testWidgets('without a plan offers setup or a preset', (tester) async {
    final db = memoryDatabase();
    await SettingsRepository(db).set(SettingKeys.onboardingDone, true);
    await pumpApp(tester, db);
    await openPlan(tester);

    expect(find.text('لا خطة بعد'), findsOneWidget);
    await tap(tester, find.text('اختر قالبًا'));
    await tap(tester, find.text('للمبتدئ'));
    final plan = (await PlanRepository(db).active())!;
    expect(plan.rules, hasLength(3));
    expect(
      find.textContaining('الباقي: مرة كل ٣٠ يومًا', findRichText: true),
      findsOneWidget,
    );
  });
}
