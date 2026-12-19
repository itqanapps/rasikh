import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/settings_repository.dart';

import '../data/test_db.dart';
import '../helpers/app.dart';
import 'today_fixture.dart';

void main() {
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('the tour shows after setup and can be skipped', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db, tour: true);
    // Not during setup.
    expect(find.text('١ من ٥'), findsNothing);
    await tapText(tester, 'ابدأ الإعداد');
    for (var i = 0; i < 5; i++) {
      await tapText(tester, 'تخطَّ');
    }

    expect(find.text('١ من ٥'), findsOneWidget);
    expect(find.textContaining('يقترح راسخ كل يوم'), findsOneWidget);
    await tapText(tester, 'تخطَّ الجولة');
    expect(find.text('١ من ٥'), findsNothing);
    expect((await SettingsRepository(db).load()).tourSeen, isTrue);
  });

  testWidgets('the tour walks through every step', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db, tour: true);

    expect(find.text('١ من ٥'), findsOneWidget);
    for (final body in [
      'الأيام الماضية',
      'خريطة حفظك',
      'خطتك بكلمات',
      'السجل',
    ]) {
      await tapText(tester, 'التالي');
      expect(find.textContaining(body), findsOneWidget);
    }
    expect(find.text('٥ من ٥'), findsOneWidget);
    await tapText(tester, 'فهمت');
    expect(find.text('٥ من ٥'), findsNothing);
    expect((await SettingsRepository(db).load()).tourSeen, isTrue);
  });

  testWidgets('the tour can be replayed from More', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    expect(find.text('١ من ٥'), findsNothing);

    await tapText(tester, 'المزيد');
    await tester.scrollUntilVisible(find.text('إعادة جولة التعريف'), 200);
    await tapText(tester, 'إعادة جولة التعريف');

    expect(find.text('١ من ٥'), findsOneWidget);
    // Back on Today, with the first task highlighted.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('تم'), findsWidgets);
  });
}
