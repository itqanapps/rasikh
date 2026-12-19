import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/features/today/widgets/day_rows.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../data/test_db.dart';
import '../helpers/app.dart';
import 'today_fixture.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder button<T>(String text) => find.widgetWithText(T, text);

  testWidgets('shows new, near and far tasks with ranges and meta', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);

    expect(find.text('السبت ١٠ رجب ١٤٤٨'), findsOneWidget);
    expect(find.text('ورد اليوم'), findsOneWidget);
    expect(find.text('متبقٍ ٣ من ٣'), findsOneWidget);
    expect(find.text('البقرة ١–٥'), findsOneWidget);
    expect(find.text('الفاتحة'), findsOneWidget);
    expect(find.text('حفظ جديد'), findsOneWidget);
    expect(find.text('مراجعة قريبة'), findsOneWidget);
    expect(find.text('مراجعة بعيدة'), findsOneWidget);
    expect(find.text('آخر يومَي حفظ'), findsNothing);
    expect(find.text('آخر ٣ أيام حفظ'), findsOneWidget);
    expect(find.text('اليوم ١٠ من ٣٠'), findsOneWidget);
    expect(find.text('٥ آيات'), findsOneWidget);
    expect(find.text('ص ٢'), findsOneWidget);
  });

  testWidgets('Done records the task and the card collapses; undo', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);

    await tap(tester, button<FilledButton>('تم').first);

    final events = await EventsRepository(db).all();
    final memorized = events.whereType<Memorized>().last;
    expect(memorized.date, testToday);
    expect(memorized.range, span(2, 1, 2, 5));
    expect(find.text('متبقٍ ٢ من ٣'), findsOneWidget);
    expect(button<TextButton>('تراجع'), findsOneWidget);
    expect(button<FilledButton>('تم'), findsNWidgets(2));

    await tap(tester, button<TextButton>('تراجع'));
    expect(
      (await EventsRepository(db).all()).whereType<Memorized>(),
      hasLength(2),
    );
    expect(button<FilledButton>('تم'), findsNWidgets(3));
  });

  testWidgets('all done shows a quiet confirmation', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    for (var i = 0; i < 3; i++) {
      await tap(tester, button<FilledButton>('تم').first);
    }
    expect(find.text('تمّ الكل'), findsOneWidget);
    expect(find.text('اكتمل ورد اليوم. بارك الله فيك.'), findsOneWidget);
    final revised = (await EventsRepository(db).all()).whereType<Revised>();
    expect(revised.map((e) => e.ruleId), [null, 'p.rotation']);
  });

  testWidgets('Not today asks first, then offers undo', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);

    // Far revision is the last card.
    await tap(tester, button<TextButton>('ليس اليوم').last);
    expect(find.text('تأجيل المراجعة البعيدة؟'), findsOneWidget);
    expect(find.textContaining('أزِح الجدول'), findsOneWidget);
    await tap(tester, find.text('نعم، ليس اليوم'));

    final skipped = (await EventsRepository(
      db,
    ).all()).whereType<Skipped>().single;
    expect(skipped.track, Track.far);
    expect(skipped.ruleId, 'p.rotation');
    expect(
      find.text('أُجّلت المراجعة البعيدة إلى ما بعد اليوم.'),
      findsOneWidget,
    );
    expect(find.text('مراجعة بعيدة'), findsNothing);

    await tap(tester, button<TextButton>('تراجع'));
    expect((await EventsRepository(db).all()).whereType<Skipped>(), isEmpty);
    expect(find.text('مراجعة بعيدة'), findsOneWidget);
  });

  testWidgets('cancelling Not today changes nothing', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await tap(tester, button<TextButton>('ليس اليوم').first);
    await tap(tester, button<TextButton>('إلغاء'));
    expect((await EventsRepository(db).all()).whereType<Skipped>(), isEmpty);
    expect(button<FilledButton>('تم'), findsNWidgets(3));
  });

  testWidgets('Adjust records a partial range', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);

    await tap(tester, button<OutlinedButton>('تعديل').first);
    expect(find.text('ماذا حفظت فعلًا؟'), findsOneWidget);
    await tap(tester, find.text('نصفه'));
    expect(find.text('البقرة ١–٣'), findsOneWidget);
    await tap(tester, button<FilledButton>('حفظ'));

    final memorized = (await EventsRepository(
      db,
    ).all()).whereType<Memorized>().last;
    expect(memorized.range, span(2, 1, 2, 3));
    expect(find.text('البقرة ١–٣'), findsOneWidget);
    expect(button<TextButton>('تراجع'), findsOneWidget);
  });

  testWidgets('full rest today from the menu, and undo', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);

    await tap(tester, find.byTooltip('خيارات اليوم'));
    await tap(tester, find.text('راحة كاملة اليوم'));
    expect(find.text('يوم راحة'), findsOneWidget);
    expect(button<FilledButton>('تم'), findsNothing);
    final plan = (await PlanRepository(db).active())!;
    expect(plan.restDays.single.kind, DateRest(testToday));
    expect(plan.restDays.single.scope, RestScope.all);

    await tap(tester, button<TextButton>('تراجع'));
    expect((await PlanRepository(db).active())!.restDays, isEmpty);
    expect(button<FilledButton>('تم'), findsNWidgets(3));
  });

  testWidgets('no new memorization today keeps revision', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);

    await tap(tester, find.byTooltip('خيارات اليوم'));
    await tap(tester, find.text('بلا حفظ جديد اليوم'));
    expect(find.text('اليوم بلا حفظ جديد، والمراجعة مستمرة.'), findsOneWidget);
    expect(find.text('حفظ جديد'), findsNothing);
    expect(button<FilledButton>('تم'), findsNWidgets(2));
  });

  testWidgets('a weekly rest day shows the rest state', (tester) async {
    final db = memoryDatabase();
    await seedStarter(
      db,
      restDays: [const RestDay(id: 'r', kind: WeekdayRest(DateTime.saturday))],
    );
    await pumpApp(tester, db);
    expect(find.text('يوم راحة'), findsOneWidget);
    expect(find.textContaining('يوم راحة بحسب خطتك.'), findsOneWidget);
    expect(button<FilledButton>('تم'), findsNothing);
  });

  testWidgets('a rest day previews tomorrow when it has tasks', (tester) async {
    final db = memoryDatabase();
    await seedStarter(
      db,
      restDays: [const RestDay(id: 'r', kind: WeekdayRest(DateTime.saturday))],
    );
    await pumpApp(tester, db);
    expect(find.text('التالي: غدًا'), findsOneWidget);
    expect(find.text('البقرة ١–٥'), findsOneWidget);
    expect(find.text('حفظ جديد'), findsOneWidget);
    expect(find.text('مراجعة قريبة'), findsOneWidget);
    expect(find.text('مراجعة بعيدة'), findsOneWidget);
    expect(button<FilledButton>('تم'), findsNothing);

    // Tapping the preview opens that day.
    await tap(tester, find.text('التالي: غدًا'));
    expect(find.text('مخطّط وقابل للتغيير'), findsOneWidget);
    expect(find.text('الأحد ١١ رجب'), findsOneWidget);
  });

  testWidgets('the preview skips rest days and names the date', (tester) async {
    final db = memoryDatabase();
    await seedStarter(
      db,
      restDays: [
        const RestDay(id: 'r1', kind: WeekdayRest(DateTime.saturday)),
        const RestDay(id: 'r2', kind: WeekdayRest(DateTime.sunday)),
      ],
    );
    await pumpApp(tester, db);
    expect(find.text('التالي: غدًا'), findsNothing);
    expect(find.text('التالي: الاثنين ١٢ رجب'), findsOneWidget);
    expect(find.text('البقرة ١–٥'), findsOneWidget);
  });

  testWidgets('no preview when nothing is planned ahead', (tester) async {
    final db = memoryDatabase();
    await seedStarter(
      db,
      restDays: [
        for (var d = DateTime.monday; d <= DateTime.sunday; d++)
          RestDay(id: 'r$d', kind: WeekdayRest(d)),
      ],
    );
    await pumpApp(tester, db);
    expect(find.text('يوم راحة'), findsOneWidget);
    expect(find.textContaining('التالي'), findsNothing);
  });

  testWidgets('recording on a rest day shows the entry; it can be removed', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(
      db,
      restDays: [const RestDay(id: 'r', kind: WeekdayRest(DateTime.saturday))],
    );
    await pumpApp(tester, db);
    expect(find.text('ما سجّلته اليوم'), findsNothing);

    await tap(tester, button<TextButton>('راجعت شيئًا اليوم؟ سجّله'));
    expect(find.text('تسجيل يدوي'), findsOneWidget);
    await tap(tester, button<FilledButton>('حفظ'));

    final revised = (await EventsRepository(db).all()).whereType<Revised>();
    expect(revised.single.date, testToday);
    expect(revised.single.range, Quran.surah(1).range);
    // Still a rest day, now with the entry and a smaller add button.
    expect(find.text('يوم راحة'), findsOneWidget);
    expect(find.text('ما سجّلته اليوم'), findsOneWidget);
    expect(find.byType(EntryRow), findsOneWidget);
    expect(button<TextButton>('راجعت شيئًا اليوم؟ سجّله'), findsNothing);
    expect(button<TextButton>('إضافة'), findsOneWidget);
    expect(find.text('التالي: غدًا'), findsOneWidget);

    await tap(tester, find.byTooltip('خيارات السجل'));
    await tap(tester, find.text('حذف'));
    expect((await EventsRepository(db).all()).whereType<Revised>(), isEmpty);
    expect(find.byType(EntryRow), findsNothing);
    expect(button<TextButton>('راجعت شيئًا اليوم؟ سجّله'), findsOneWidget);

    await tap(tester, button<SnackBarAction>('تراجع'));
    expect(find.byType(EntryRow), findsOneWidget);
  });

  testWidgets('a past day shows its entries; a future day its plan', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);

    await tap(tester, find.bySemanticsLabel('الجمعة ٩ رجب'));
    expect(find.text('ما أُنجز'), findsOneWidget);
    expect(find.text('الفاتحة ٦–٧'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('الأحد ١١ رجب'));
    expect(find.text('مخطّط وقابل للتغيير'), findsOneWidget);
    await tap(tester, button<OutlinedButton>('اجعله يوم راحة'));
    final plan = (await PlanRepository(db).active())!;
    expect(plan.restDays.single.kind, DateRest(testToday.addDays(1)));
    expect(button<OutlinedButton>('إلغاء يوم الراحة'), findsOneWidget);

    await tap(tester, button<TextButton>('العودة إلى اليوم'));
    expect(find.text('ورد اليوم'), findsOneWidget);
  });
}
