import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/app/app.dart';
import 'package:rasikh/app/preferences.dart';

void main() {
  testWidgets('starts on Today in Arabic RTL and switches tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: RasikhApp()));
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
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(localeProvider.notifier).set(const Locale('en'));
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
