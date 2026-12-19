import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/data/events_repository.dart';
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
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openProgress(WidgetTester tester) =>
      tap(tester, find.text('التقدّم').last);

  testWidgets('map shows unit states with a legend', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openProgress(tester);

    expect(find.bySemanticsLabel('سورة الفاتحة، قيد التثبيت'), findsOneWidget);
    expect(find.bySemanticsLabel('سورة الملك، لم يبدأ'), findsOneWidget);
    expect(find.bySemanticsLabel('سورة الناس، راسخ'), findsOneWidget);
    expect(find.text('يحتاج مراجعة'), findsOneWidget);

    await tap(tester, find.text('جزء'));
    expect(find.bySemanticsLabel('الجزء ٣٠، راسخ'), findsOneWidget);
    expect(find.bySemanticsLabel('الجزء ١، جزئي'), findsOneWidget);
  });

  testWidgets('empty map offers to mark what is memorized', (tester) async {
    final db = memoryDatabase();
    await PlanRepository(db).save(
      PlanPreset.starter.build(
        id: 'p',
        name: 'للمبتدئ',
        createdAt: LocalDate(2026, 12, 10),
      ),
    );
    await SettingsRepository(db).set(SettingKeys.onboardingDone, true);
    await pumpApp(tester, db);
    await openProgress(tester);

    expect(find.text('حدّد ما تحفظه لتظهر خريطتك هنا.'), findsOneWidget);
    expect(find.bySemanticsLabel('سورة الناس، لم يبدأ'), findsOneWidget);
    await tap(tester, find.text('تحديد المحفوظ'));
    await tap(tester, find.bySemanticsLabel(RegExp('^الجزء ٣٠،')));
    await tap(tester, find.text('حفظ'));

    final imported = (await EventsRepository(
      db,
    ).all()).whereType<Imported>().single;
    expect(imported.range, madaniLayout.unitRange(QuranDivision.juz, 30));
    expect(imported.strength, Strength.solid);
    expect(find.text('حدّد ما تحفظه لتظهر خريطتك هنا.'), findsNothing);
    expect(find.bySemanticsLabel('سورة الناس، راسخ'), findsOneWidget);
  });

  testWidgets('cell sheet marks a surah memorized, with undo', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openProgress(tester);

    await tap(tester, find.bySemanticsLabel('سورة الملك، لم يبدأ'));
    expect(find.text('سورة الملك'), findsOneWidget);
    expect(find.text('لا شيء بعد'), findsNWidgets(2));
    await tap(tester, find.text('تحديد كمحفوظ'));

    final imported = (await EventsRepository(
      db,
    ).all()).whereType<Imported>().last;
    expect(imported.range, Quran.surah(67).range);
    expect(imported.date, testToday);
    expect(imported.strength, Strength.solid);
    expect(find.bySemanticsLabel('سورة الملك، راسخ'), findsOneWidget);

    await tap(tester, find.text('تراجع'));
    expect(find.bySemanticsLabel('سورة الملك، لم يبدأ'), findsOneWidget);
  });

  testWidgets('cell sheet records a revision and unmarks', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openProgress(tester);

    await tap(tester, find.bySemanticsLabel('سورة الناس، راسخ'));
    await tap(tester, find.text('روجعت اليوم'));
    final revised = (await EventsRepository(
      db,
    ).all()).whereType<Revised>().single;
    expect(revised.range, Quran.surah(114).range);
    expect(revised.ruleId, isNull);
    expect(revised.source, RevisionSource.map);

    await tap(tester, find.bySemanticsLabel('سورة الناس، راسخ'));
    expect(find.textContaining('(اليوم)'), findsOneWidget);
    await tap(tester, find.text('ليست محفوظة'));
    final unmarked = (await EventsRepository(
      db,
    ).all()).whereType<Unmarked>().single;
    expect(unmarked.range, Quran.surah(114).range);
    expect(find.bySemanticsLabel('سورة الناس، لم يبدأ'), findsOneWidget);
  });

  testWidgets('stats show totals, distribution and the estimate', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await SettingsRepository(db).set(SettingKeys.estimatedCompletion, true);
    await pumpApp(tester, db);
    await openProgress(tester);

    // Juz 30 (23 pages) and al-Fatiha (1 page): 24 of 604 pages.
    expect(find.text('١٫٢'), findsOneWidget);
    expect(find.text('جزء محفوظ (٤٪)'), findsOneWidget);

    await tap(tester, find.text('الإحصاءات التفصيلية'));
    expect(find.text('٥٧١'), findsOneWidget);
    expect(find.text('٢٤'), findsOneWidget);
    expect(find.text('٢٣ صفحة'), findsOneWidget);
    expect(find.text('صفحة واحدة'), findsOneWidget);
    expect(find.text('هذا الأسبوع: صفحة واحدة'), findsOneWidget);
    expect(find.textContaining('تختم حفظ المصحف نحو'), findsOneWidget);
  });

  testWidgets('stats with nothing memorized show zero everywhere', (
    tester,
  ) async {
    final db = memoryDatabase();
    await PlanRepository(db).save(
      PlanPreset.starter.build(
        id: 'p',
        name: 'للمبتدئ',
        createdAt: LocalDate(2026, 12, 10),
      ),
    );
    await SettingsRepository(db).set(SettingKeys.onboardingDone, true);
    await pumpApp(tester, db);
    await openProgress(tester);
    await tap(tester, find.text('الإحصاءات التفصيلية'));

    // Ayahs, pages and juz.
    expect(find.text('٠'), findsNWidgets(3));
    expect(find.text('٠٪'), findsOneWidget);
    expect(find.text('٠٫٥'), findsNothing);
  });

  testWidgets('hidden estimate can be turned on from stats', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openProgress(tester);
    await tap(tester, find.text('الإحصاءات التفصيلية'));

    expect(find.text('التاريخ المتوقع للختم'), findsOneWidget);
    expect(find.textContaining('مخفي حاليًا'), findsOneWidget);
    expect(find.textContaining('تختم حفظ المصحف نحو'), findsNothing);

    // Cancel leaves it off.
    await tap(tester, find.text('إظهار التقدير'));
    expect(find.text('إظهار التاريخ المتوقع؟'), findsOneWidget);
    expect(
      find.textContaining('من «المزيد» ضمن «الحفظ والمراجعة»'),
      findsOneWidget,
    );
    await tap(tester, find.text('إلغاء'));
    expect(find.text('إظهار التاريخ المتوقع؟'), findsNothing);
    expect(find.textContaining('تختم حفظ المصحف نحو'), findsNothing);
    expect((await SettingsRepository(db).load()).estimatedCompletion, isFalse);

    // Confirm turns it on.
    await tap(tester, find.text('إظهار التقدير'));
    await tap(tester, find.text('إظهار'));
    expect(find.textContaining('تختم حفظ المصحف نحو'), findsOneWidget);
    expect(find.text('إظهار التقدير'), findsNothing);
    expect((await SettingsRepository(db).load()).estimatedCompletion, isTrue);
  });
}
