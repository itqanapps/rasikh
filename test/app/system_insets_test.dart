import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/shared/widgets/app_sheet.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../data/test_db.dart';
import '../features/today_fixture.dart';
import '../helpers/app.dart';

/// Height of the simulated three-button navigation bar.
const inset = 48.0;

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Fails unless every widget found by [finder] sits fully above the
  /// system navigation bar.
  void expectAboveInset(WidgetTester tester, Finder finder) {
    expect(finder, findsWidgets);
    final limit =
        tester.view.physicalSize.height / tester.view.devicePixelRatio - inset;
    for (final element in finder.evaluate()) {
      final rect = tester.getRect(find.byElementPredicate((e) => e == element));
      expect(
        rect.bottom,
        lessThanOrEqualTo(limit),
        reason: '${element.widget} ends at ${rect.bottom}, under the bar',
      );
    }
  }

  testWidgets('setup footer stays above the navigation bar', (tester) async {
    await pumpApp(tester, memoryDatabase(), bottomInset: inset);
    expectAboveInset(tester, find.text('ابدأ الإعداد'));
    await tap(tester, find.text('ابدأ الإعداد'));
    expectAboveInset(tester, find.text('التالي'));
  });

  testWidgets('tabs stay above the navigation bar', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db, bottomInset: inset);
    expectAboveInset(tester, find.byType(NavigationDestination));
  });

  testWidgets('sheet actions stay above the navigation bar', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db, bottomInset: inset);
    await tap(tester, find.text('التقدّم').last);
    await tap(tester, find.bySemanticsLabel('سورة الملك، لم يبدأ'));

    final sheet = find.byType(SheetScaffold);
    expect(sheet, findsOneWidget);
    expectAboveInset(
      tester,
      find.descendant(
        of: sheet,
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
  });

  testWidgets('a tall sheet scrolls its actions above the bar', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db, bottomInset: inset);
    final context = tester.element(find.byType(NavigationBar));
    showAppSheet<void>(
      context,
      builder: (_) => SheetScaffold(
        title: 'tall',
        body: const SizedBox(height: 3000),
        actions: [FilledButton(onPressed: () {}, child: const Text('ok'))],
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(SheetScaffold), const Offset(0, -4000));
    await tester.pumpAndSettle();
    expectAboveInset(tester, find.text('ok'));
  });

  testWidgets('rule editor bar stays above the navigation bar', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db, bottomInset: inset);
    await tap(tester, find.text('الخطة').last);
    await tap(tester, find.text('إضافة قاعدة'));
    expectAboveInset(tester, find.text('حفظ القاعدة'));
  });

  testWidgets('mark memorized footer stays above the navigation bar', (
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
    await pumpApp(tester, db, bottomInset: inset);
    await tap(tester, find.text('التقدّم').last);
    await tap(tester, find.text('تحديد المحفوظ'));
    expectAboveInset(tester, find.text('حفظ'));
  });

  testWidgets('stats in the shell are not padded twice', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db, bottomInset: inset);
    await tap(tester, find.text('التقدّم').last);
    await tap(tester, find.text('الإحصاءات التفصيلية'));

    // The navigation bar of the shell already takes the inset.
    final list = tester.widget<ListView>(find.byType(ListView).last);
    expect((list.padding! as EdgeInsetsDirectional).bottom, 24);
    final button = find.text('إظهار التقدير');
    await tester.scrollUntilVisible(button, 200);
    final navTop = tester.getTopLeft(find.byType(NavigationBar)).dy;
    expect(tester.getRect(button).bottom, lessThanOrEqualTo(navTop));
  });
}
