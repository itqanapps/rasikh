import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/shared/widgets/directional_chevron.dart';
import 'package:rasikh/shared/widgets/range_picker.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../helpers/wrap.dart';

void main() {
  final mulk13to22 = AyahRange(AyahRef(67, 13).index, AyahRef(67, 22).index);

  testWidgets('edits ayahs in a surah and switches to pages', (tester) async {
    AyahRange? value;
    await pumpWrapped(
      tester,
      RangePicker(
        initial: mulk13to22,
        suggested: mulk13to22,
        onChanged: (v) => value = v,
      ),
    );
    expect(find.text('الملك ١٣–٢٢'), findsOneWidget);
    expect(find.text('١٠ آيات'), findsOneWidget);

    // Decrease the last ayah twice.
    await tester.tap(find.bySemanticsLabel('إنقاص').last);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('إنقاص').last);
    await tester.pump();
    expect(value, AyahRange(AyahRef(67, 13).index, AyahRef(67, 20).index));
    expect(find.text('الملك ١٣–٢٠'), findsOneWidget);

    await tester.tap(find.text('نصفه'));
    await tester.pump();
    expect(value, AyahRange(AyahRef(67, 13).index, AyahRef(67, 17).index));

    await tester.tap(find.text('بالصفحات'));
    await tester.pump();
    expect(find.text('ص ٥٦٣'), findsOneWidget);
    expect(value, madaniLayout.pageRange(563));
  });

  testWidgets('a range across surahs opens in pages', (tester) async {
    await pumpWrapped(
      tester,
      RangePicker(
        initial: AyahRange(AyahRef(66, 1).index, AyahRef(67, 12).index),
        onChanged: (_) {},
      ),
    );
    expect(find.text('ص ٥٦٠–٥٦٢'), findsOneWidget);
    expect(find.text('٣ صفحات'), findsOneWidget);
    expect(find.text('نصفه'), findsNothing);
  });

  testWidgets('surah field chevron points forward (left in RTL)', (
    tester,
  ) async {
    await pumpWrapped(
      tester,
      RangePicker(initial: mulk13to22, onChanged: (_) {}),
    );
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(DirectionalChevron),
        matching: find.byType(CustomPaint),
      ),
    );
    expect((paint.painter! as ChevronPainter).pointsLeft, isTrue);
  });
}
