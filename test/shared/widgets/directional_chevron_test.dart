import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/shared/widgets/directional_chevron.dart';

void main() {
  Future<ChevronPainter> pump(
    WidgetTester tester,
    TextDirection textDirection,
    ChevronDirection direction,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: textDirection,
        child: Center(child: DirectionalChevron(direction: direction)),
      ),
    );
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(DirectionalChevron),
        matching: find.byType(CustomPaint),
      ),
    );
    return paint.painter! as ChevronPainter;
  }

  testWidgets('forward points left in RTL', (tester) async {
    final p = await pump(tester, TextDirection.rtl, ChevronDirection.forward);
    expect(p.pointsLeft, isTrue);
  });

  testWidgets('forward points right in LTR', (tester) async {
    final p = await pump(tester, TextDirection.ltr, ChevronDirection.forward);
    expect(p.pointsLeft, isFalse);
  });

  testWidgets('back points right in RTL', (tester) async {
    final p = await pump(tester, TextDirection.rtl, ChevronDirection.back);
    expect(p.pointsLeft, isFalse);
  });

  testWidgets('back points left in LTR', (tester) async {
    final p = await pump(tester, TextDirection.ltr, ChevronDirection.back);
    expect(p.pointsLeft, isTrue);
  });
}
