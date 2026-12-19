import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/shared/widgets/snack.dart';

void main() {
  Future<void> pumpButton(
    WidgetTester tester,
    void Function(ScaffoldMessengerState) onTap,
  ) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => onTap(ScaffoldMessenger.of(context)),
            child: const Text('show'),
          ),
        ),
      ),
    ),
  );

  testWidgets('a plain snack bar dismisses itself', (tester) async {
    await pumpButton(tester, (m) => showSnack(m, 'saved'));
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    expect(find.text('saved'), findsOneWidget);
    await tester.pump(snackDuration);
    await tester.pumpAndSettle();
    expect(find.text('saved'), findsNothing);
  });

  testWidgets('an undo snack bar dismisses itself after its duration', (
    tester,
  ) async {
    var undone = false;
    await pumpButton(
      tester,
      (m) => showSnack(
        m,
        'deleted',
        actionLabel: 'undo',
        onAction: () => undone = true,
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    expect(find.text('undo'), findsOneWidget);
    await tester.pump(snackActionDuration - const Duration(seconds: 1));
    expect(find.text('deleted'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('deleted'), findsNothing);
    expect(undone, isFalse);
  });

  testWidgets('an undo snack bar stays with a screen reader', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpButton(
      tester,
      (m) => showSnack(m, 'deleted', actionLabel: 'undo', onAction: () {}),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.text('deleted'), findsOneWidget);
  });

  testWidgets('a new snack bar replaces the current one', (tester) async {
    var n = 0;
    await pumpButton(tester, (m) => showSnack(m, 'message ${++n}'));
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    expect(find.text('message 1'), findsNothing);
    expect(find.text('message 2'), findsOneWidget);
  });
}
