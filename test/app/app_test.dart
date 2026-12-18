import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/app/app.dart';
import 'package:rasikh/data/providers.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';

import '../data/test_db.dart';

void main() {
  testWidgets('starts on Today in Arabic RTL and switches tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(memoryDatabase())],
        child: const RasikhApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('مهام اليوم ستظهر هنا.'), findsOneWidget);
    final direction = Directionality.of(
      tester.element(find.byType(Scaffold).last),
    );
    expect(direction, TextDirection.rtl);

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
    final container = testContainer(db: db, initial: await settings.load());
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const RasikhApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text("Today's tasks will appear here."), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    final direction = Directionality.of(
      tester.element(find.byType(Scaffold).last),
    );
    expect(direction, TextDirection.ltr);
  });
}
