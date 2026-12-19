import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh/shared/widgets/number_stepper.dart';
import 'package:rasikh/shared/widgets/range_picker.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../data/test_db.dart';
import '../../helpers/wrap.dart';

void main() {
  /// A 320 dp wide phone with [textScale].
  void narrowPhone(WidgetTester tester, double textScale) {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  /// Number of lines [paragraph] lays its text out on.
  int lineCount(RenderParagraph paragraph) {
    final text = paragraph.text.toPlainText();
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: text.length),
    );
    return boxes.map((b) => b.top).toSet().length;
  }

  /// Every text inside the steppers renders on one line, unclipped.
  void expectSingleLines(WidgetTester tester, List<String> numbers) {
    for (final number in numbers) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(NumberStepper),
          matching: find.text(number),
        ),
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: number);
      expect(lineCount(paragraph), 1, reason: number);
    }
    final labels = find.descendant(
      of: find.byType(NumberStepper),
      matching: find.byWidgetPredicate(
        (w) => w is Text && w.style?.fontSize != 24,
      ),
    );
    for (final label in labels.evaluate()) {
      final paragraph = label.renderObject! as RenderParagraph;
      expect(lineCount(paragraph), 1);
    }
  }

  Offset topLeft(WidgetTester tester, int index) =>
      tester.getTopLeft(find.byType(NumberStepper).at(index));

  final baqarahEnd = AyahRange(AyahRef(2, 280).index, AyahRef(2, 286).index);
  final lastPages = AyahRange(
    madaniLayout.pageRange(602).start,
    madaniLayout.pageRange(604).end,
  );

  for (final digits in DigitStyle.values) {
    final western = digits == DigitStyle.western;
    String n(String latin) => western ? latin : applyDigitStyle(latin, digits);

    for (final scale in [1.0, 1.5]) {
      testWidgets('range picker at 320 dp, $digits, text scale $scale', (
        tester,
      ) async {
        narrowPhone(tester, scale);
        final db = memoryDatabase();
        await SettingsRepository(db).set(SettingKeys.digits, digits);
        final container = testContainer(
          db: db,
          initial: const AppSettings().copyWith(SettingKeys.digits, digits),
        );

        // Ayahs: up to 286.
        await pumpWrapped(
          tester,
          RangePicker(initial: baqarahEnd, onChanged: (_) {}),
          container: container,
        );
        expectSingleLines(tester, [n('280'), n('286')]);
        // Too narrow for two comfortable steppers: stacked.
        expect(topLeft(tester, 1).dy, greaterThan(topLeft(tester, 0).dy));

        // Pages: up to 604.
        await pumpWrapped(
          tester,
          RangePicker(
            key: const ValueKey('pages'),
            initial: lastPages,
            onChanged: (_) {},
          ),
          container: container,
        );
        expectSingleLines(tester, [n('602'), n('604')]);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('side by side when wide enough', (tester) async {
    tester.view.physicalSize = const Size(480, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpWrapped(
      tester,
      RangePicker(initial: baqarahEnd, onChanged: (_) {}),
    );
    expect(topLeft(tester, 1).dy, topLeft(tester, 0).dy);
    expectSingleLines(tester, ['٢٨٠', '٢٨٦']);
  });

  testWidgets('a lone stepper in a narrow box shrinks its number', (
    tester,
  ) async {
    narrowPhone(tester, 1.5);
    await pumpWrapped(
      tester,
      Center(
        child: SizedBox(
          width: 150,
          child: NumberStepper(
            label: 'إلى آية في السورة',
            value: 604,
            min: 1,
            max: 604,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expectSingleLines(tester, ['٦٠٤']);
    final box = tester.renderObject<RenderBox>(find.byType(FittedBox));
    final text = tester.renderObject<RenderBox>(find.text('٦٠٤'));
    expect(box.size.width, lessThan(text.size.width));
    expect(tester.takeException(), isNull);
  });
}
