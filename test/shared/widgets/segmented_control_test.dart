import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/shared/widgets/segmented_control.dart';

import '../../helpers/wrap.dart';

void main() {
  testWidgets('dense segments have 48dp tap targets and labels', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var selected = 1;
    await pumpWrapped(
      tester,
      SizedBox(
        width: 220,
        child: StatefulBuilder(
          builder: (context, setState) => SegmentedControl<int>(
            dense: true,
            segments: const [
              Segment(1, 'Hijri'),
              Segment(2, 'Gregorian'),
              Segment(3, 'Both'),
            ],
            selected: selected,
            onChanged: (v) => setState(() => selected = v),
          ),
        ),
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.text('Gregorian'));
    await tester.pump();
    expect(selected, 2);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Gregorian')),
      isSemantics(label: 'Gregorian', isSelected: true, isButton: true),
    );
    handle.dispose();
  });
}
