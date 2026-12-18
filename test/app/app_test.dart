import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';

import '../data/test_db.dart';
import '../helpers/app.dart';

void main() {
  testWidgets('a fresh install opens first-run setup in Arabic RTL', (
    tester,
  ) async {
    await pumpApp(tester, memoryDatabase());

    expect(find.text('ابدأ الإعداد'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    final direction = Directionality.of(
      tester.element(find.byType(Scaffold).last),
    );
    expect(direction, TextDirection.rtl);
  });

  testWidgets('after setup the tabs work', (tester) async {
    final db = memoryDatabase();
    await SettingsRepository(db).set(SettingKeys.onboardingDone, true);
    await pumpApp(tester, db);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('مهام اليوم ستظهر هنا.'), findsOneWidget);

    await tester.tap(find.text('الخطة'));
    await tester.pumpAndSettle();
    expect(find.text('ملخّص الخطة ومحرّرها سيظهران هنا.'), findsOneWidget);

    await tester.tap(find.text('المزيد'));
    await tester.pumpAndSettle();
    expect(find.text('السجلّ والإعدادات والتصدير ستظهر هنا.'), findsOneWidget);
  });

  testWidgets('English locale is LTR', (tester) async {
    final db = memoryDatabase();
    final settings = SettingsRepository(db);
    await settings.set(SettingKeys.language, AppLanguage.en);
    await settings.set(SettingKeys.onboardingDone, true);
    await pumpApp(tester, db);

    expect(find.text("Today's tasks will appear here."), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    final direction = Directionality.of(
      tester.element(find.byType(Scaffold).last),
    );
    expect(direction, TextDirection.ltr);
  });
}
