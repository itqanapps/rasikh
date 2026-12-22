import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/app/theme/tokens.dart';
import 'package:rasikh/data/database.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh/features/progress/widgets/map_style.dart';
import 'package:rasikh/shared/widgets/choice_card.dart';
import 'package:rasikh/features/progress/widgets/unit_state_shape.dart';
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

  /// The starter seed plus al-Mulk imported as weak, which makes it due.
  Future<void> seedWithDue(AppDatabase db) async {
    await seedStarter(db);
    await EventsRepository(db).add(
      Imported(
        id: 'i2',
        date: LocalDate(2026, 12, 10),
        createdAt: DateTime.utc(2026, 12, 10),
        range: Quran.surah(67).range,
        strength: Strength.weak,
      ),
    );
  }

  Finder cellPaint(String label) => find.descendant(
    of: find.bySemanticsLabel(label),
    matching: find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is UnitStatePainter,
    ),
  );

  double opacityOf(WidgetTester tester, String label) => tester
      .widget<AnimatedOpacity>(
        find.descendant(
          of: find.bySemanticsLabel(label),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  testWidgets('partial cells are half filled, due cells carry a mark', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedWithDue(db);
    await pumpApp(tester, db);
    await openProgress(tester);
    const c = AppColors.light;

    // Due: the fill, the inner ring and a dot in the top end (left in RTL)
    // corner.
    final due = tester.renderObject<RenderBox>(
      cellPaint('سورة الملك، يحتاج مراجعة'),
    );
    final ring = dueRingColor(c.mapDue);
    expect(
      due,
      paints
        ..rect(color: c.mapDue)
        ..rrect(color: ring)
        ..circle(x: 6, y: 6, radius: 2.5, color: ring),
    );
    expect(
      tester.renderObject<RenderBox>(cellPaint('سورة الناس، راسخ')),
      isNot(paints..circle()),
    );

    // Partial: the not-started fill with the start (right in RTL) half in
    // the partial fill.
    await tap(tester, find.text('جزء'));
    final partial = tester.renderObject<RenderBox>(cellPaint('الجزء ١، جزئي'));
    final size = partial.size;
    expect(
      partial,
      paints
        ..rect(color: c.mapNotStarted)
        ..path(
          color: c.mapPartial,
          includes: [Offset(size.width - 3, size.height - 3)],
          excludes: [const Offset(3, 3)],
        )
        ..line(color: partialEdgeColor(c)),
    );
    expect(
      tester.renderObject<RenderBox>(cellPaint('الجزء ٣٠، راسخ')),
      isNot(paints..path()),
    );

    // The legend uses the same shapes.
    expect(
      find.descendant(
        of: find.bySemanticsLabel('إظهار «جزئي» فقط'),
        matching: find.byType(StateSwatch),
      ),
      findsOneWidget,
    );
  });

  testWidgets('legend tap highlights one state', (tester) async {
    final db = memoryDatabase();
    await seedWithDue(db);
    await pumpApp(tester, db);
    await openProgress(tester);
    const showDue = 'إظهار «يحتاج مراجعة» فقط';
    const showEstablished = 'إظهار «راسخ» فقط';
    const mulk = 'سورة الملك، يحتاج مراجعة';
    const nas = 'سورة الناس، راسخ';
    const fatiha = 'سورة الفاتحة، قيد التثبيت';

    expect(tester.getSize(find.bySemanticsLabel(showDue)).height, 48);
    expect(
      tester.getSemantics(find.bySemanticsLabel(showDue)),
      isSemantics(isButton: true, hasSelectedState: true, isSelected: false),
    );
    expect(opacityOf(tester, nas), 1);

    await tap(tester, find.bySemanticsLabel(showDue));
    expect(
      tester.getSemantics(find.bySemanticsLabel(showDue)),
      isSemantics(isButton: true, hasSelectedState: true, isSelected: true),
    );
    expect(opacityOf(tester, mulk), 1);
    expect(opacityOf(tester, nas), lessThan(0.5));
    expect(opacityOf(tester, fatiha), lessThan(0.5));

    // Dimmed cells stay tappable.
    await tap(tester, find.bySemanticsLabel(nas));
    expect(find.text('روجعت اليوم'), findsOneWidget);
    await tester.tapAt(const Offset(200, 50));
    await tester.pumpAndSettle();

    // Another item switches.
    await tap(tester, find.bySemanticsLabel(showEstablished));
    expect(
      tester.getSemantics(find.bySemanticsLabel(showDue)),
      isSemantics(isButton: true, hasSelectedState: true, isSelected: false),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(showEstablished)),
      isSemantics(isButton: true, hasSelectedState: true, isSelected: true),
    );
    expect(opacityOf(tester, nas), 1);
    expect(opacityOf(tester, mulk), lessThan(0.5));

    // It holds across divisions.
    await tap(tester, find.text('جزء'));
    expect(opacityOf(tester, 'الجزء ٣٠، راسخ'), 1);
    expect(opacityOf(tester, 'الجزء ١، جزئي'), lessThan(0.5));

    // Tapping it again shows all.
    await tap(tester, find.bySemanticsLabel(showEstablished));
    expect(
      tester.getSemantics(find.bySemanticsLabel(showEstablished)),
      isSemantics(isButton: true, hasSelectedState: true, isSelected: false),
    );
    expect(opacityOf(tester, 'الجزء ١، جزئي'), 1);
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
    expect(find.text('كيف تحفظه؟'), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoiceCard, 'حفظته الآن'));

    final memorized = (await EventsRepository(
      db,
    ).all()).whereType<Memorized>().last;
    expect(memorized.range, Quran.surah(67).range);
    expect(memorized.date, testToday);
    expect(find.bySemanticsLabel('سورة الملك، قيد التثبيت'), findsOneWidget);

    await tap(tester, find.text('تراجع'));
    expect(find.bySemanticsLabel('سورة الملك، لم يبدأ'), findsOneWidget);
  });

  testWidgets('cell sheet marks a surah memorized as Rasikh or weak', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openProgress(tester);

    Future<Imported> markAs(String label, String choice) async {
      await tap(tester, find.bySemanticsLabel('$label، لم يبدأ'));
      await tap(tester, find.text('تحديد كمحفوظ'));
      await tap(tester, find.widgetWithText(ChoiceCard, choice));
      return (await EventsRepository(db).all()).whereType<Imported>().last;
    }

    final solid = await markAs('سورة الملك', 'راسخ');
    expect(solid.range, Quran.surah(67).range);
    expect(solid.strength, Strength.solid);
    expect(find.bySemanticsLabel('سورة الملك، راسخ'), findsOneWidget);
    await tap(tester, find.text('تراجع'));

    final weak = await markAs('سورة القلم', 'يحتاج مراجعة');
    expect(weak.range, Quran.surah(68).range);
    expect(weak.strength, Strength.weak);
    expect(find.bySemanticsLabel('سورة القلم، يحتاج مراجعة'), findsOneWidget);
  });

  testWidgets('established material can be marked as needing revision', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openProgress(tester);

    // Only for established units: not for consolidating al-Fatiha.
    await tap(tester, find.bySemanticsLabel('سورة الفاتحة، قيد التثبيت'));
    expect(find.widgetWithText(OutlinedButton, 'يحتاج مراجعة'), findsNothing);
    Navigator.of(tester.element(find.text('سورة الفاتحة'))).pop();
    await tester.pumpAndSettle();

    await tap(tester, find.bySemanticsLabel('سورة الناس، راسخ'));
    await tap(tester, find.widgetWithText(OutlinedButton, 'يحتاج مراجعة'));
    final weak = (await EventsRepository(db).all()).whereType<Imported>().last;
    expect(weak.range, Quran.surah(114).range);
    expect(weak.strength, Strength.weak);
    expect(find.text('عُلِّم أنه يحتاج مراجعة.'), findsOneWidget);
    expect(find.bySemanticsLabel('سورة الناس، يحتاج مراجعة'), findsOneWidget);

    // A strength mark is not a memorization date.
    await tap(tester, find.bySemanticsLabel('سورة الناس، يحتاج مراجعة'));
    expect(find.textContaining('(اليوم)'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'يحتاج مراجعة'), findsNothing);
    Navigator.of(tester.element(find.text('سورة الناس'))).pop();
    await tester.pumpAndSettle();

    await tap(tester, find.text('تراجع'));
    expect(find.bySemanticsLabel('سورة الناس، راسخ'), findsOneWidget);
    expect(
      (await EventsRepository(db).all()).whereType<Imported>(),
      hasLength(1),
    );
  });

  testWidgets('a partial unit offers needs revision when its part is Rasikh', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await EventsRepository(db).add(
      Imported(
        id: 'i2',
        date: LocalDate(2026, 12, 10),
        createdAt: DateTime.utc(2026, 12, 10, 1),
        range: AyahRange(AyahRef(2, 1).index, AyahRef(2, 5).index),
        strength: Strength.solid,
      ),
    );
    await pumpApp(tester, db);
    await openProgress(tester);

    // Al-Baqarah 1-5 known well: partial, but its memorized part is Rasikh.
    await tap(tester, find.bySemanticsLabel('سورة البقرة، جزئي'));
    await tap(tester, find.widgetWithText(OutlinedButton, 'يحتاج مراجعة'));
    final weak = (await EventsRepository(db).all()).whereType<Imported>().last;
    expect(weak.range, AyahRange(AyahRef(2, 1).index, AyahRef(2, 5).index));
    expect(weak.strength, Strength.weak);

    await tap(tester, find.text('جزء'));
    // Juz 1: only consolidating al-Fatiha 1-7 is memorized.
    await tap(tester, find.bySemanticsLabel('الجزء ١، جزئي'));
    expect(find.widgetWithText(OutlinedButton, 'يحتاج مراجعة'), findsNothing);
    Navigator.of(tester.element(find.text('الجزء ١'))).pop();
    await tester.pumpAndSettle();

    // Hizb 59 is the first half of juz 30: wholly established.
    await tap(tester, find.text('حزب'));
    await tap(tester, find.bySemanticsLabel('الحزب ٥٩، راسخ'));
    expect(find.widgetWithText(OutlinedButton, 'يحتاج مراجعة'), findsOneWidget);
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

  Future<void> useEnglish(AppDatabase db) async {
    final settings = SettingsRepository(db);
    await settings.set(SettingKeys.language, AppLanguage.en);
    await settings.set(SettingKeys.digits, DigitStyle.western);
  }

  testWidgets('English map: transliterated names and the Rasikh state', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await useEnglish(db);
    await pumpApp(tester, db);
    await tap(tester, find.text('Progress').last);

    expect(find.bySemanticsLabel('Surah An-Nās, Rasikh'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Surah Al-Fātihah, Consolidating'),
      findsOneWidget,
    );
    expect(find.text('Rasikh'), findsOneWidget);
    expect(find.text('Established'), findsNothing);

    await tap(tester, find.bySemanticsLabel('Surah An-Nās, Rasikh'));
    expect(find.text('Surah An-Nās'), findsOneWidget);
    expect(find.text('Rasikh'), findsNWidgets(2));

    // The state info explains the name.
    Navigator.of(tester.element(find.text('Surah An-Nās'))).pop();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Detailed stats'));
    await tap(tester, find.byIcon(Icons.info_outline).first);
    expect(
      find.textContaining('"Rasikh": firmly rooted, solid in memory'),
      findsOneWidget,
    );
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
