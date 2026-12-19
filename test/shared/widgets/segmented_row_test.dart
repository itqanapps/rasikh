import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/features/settings/settings_sections.dart';
import 'package:rasikh/shared/widgets/list_card.dart';
import 'package:rasikh/shared/widgets/segmented_control.dart';

import '../../data/test_db.dart';
import '../../helpers/wrap.dart';

/// Loads the app's bundled fonts so text is measured as on a device.
Future<void> loadAppFonts() async {
  const fonts = {
    'NotoSansArabic': 'noto_sans_arabic/NotoSansArabic-Variable.ttf',
    'NotoKufiArabic': 'noto_kufi_arabic/NotoKufiArabic-Variable.ttf',
    'Inter': 'inter/Inter-Variable.ttf',
  };
  for (final MapEntry(key: family, value: path) in fonts.entries) {
    final bytes = File('assets/fonts/$path').readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

void main() {
  setUpAll(loadAppFonts);

  void phone(WidgetTester tester, double width, double textScale) {
    tester.view.physicalSize = Size(width, 900);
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

  /// The settings sections with segments, padded as on the More page.
  Widget settings() => const Padding(
    padding: EdgeInsetsDirectional.fromSTEB(20, 24, 20, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [DisplaySettings(), DateSettings()],
    ),
  );

  Future<void> pumpSettings(WidgetTester tester, Locale locale) async {
    final db = memoryDatabase();
    await SettingsRepository(
      db,
    ).set(SettingKeys.calendarDisplay, CalendarDisplay.both);
    final container = testContainer(
      db: db,
      initial: const AppSettings().copyWith(
        SettingKeys.calendarDisplay,
        CalendarDisplay.both,
      ),
    );
    await pumpWrapped(tester, settings(), container: container, locale: locale);
  }

  Finder rows() => find.byWidgetPredicate((w) => w is SegmentedRow);

  /// Whether the segments of [row] share the title's line.
  bool inline(WidgetTester tester, Finder row) {
    final title = find
        .descendant(of: row, matching: find.byType(Text))
        .first;
    final control = find.descendant(
      of: row,
      matching: find.byWidgetPredicate((w) => w is SegmentedControl),
    );
    return tester.getRect(control).top < tester.getRect(title).bottom;
  }

  /// Titles and segment labels each render on one line, at full size.
  void expectTidy(WidgetTester tester) {
    expect(tester.takeException(), isNull);
    final found = rows().evaluate().length;
    expect(found, 4);
    for (var i = 0; i < found; i++) {
      final row = rows().at(i);
      final title = tester.renderObject<RenderParagraph>(
        find.descendant(of: row, matching: find.byType(Text)).first,
      );
      expect(lineCount(title), 1, reason: title.text.toPlainText());
      final labels = find.descendant(
        of: find.descendant(of: row, matching: find.byType(FittedBox)),
        matching: find.byType(Text),
      );
      for (final label in labels.evaluate()) {
        final paragraph = label.renderObject! as RenderParagraph;
        final text = paragraph.text.toPlainText();
        expect(lineCount(paragraph), 1, reason: text);
        // Not shrunk to fit: the segment has room for the label.
        final box = label.findAncestorRenderObjectOfType<RenderFittedBox>()!;
        expect(
          paragraph.size.width,
          lessThanOrEqualTo(box.size.width + 0.01),
          reason: text,
        );
      }
    }
  }

  for (final locale in const [Locale('ar'), Locale('en')]) {
    for (final width in [320.0, 360.0]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets(
          'settings segments at $width dp, ${locale.languageCode}, '
          'text scale $scale',
          (tester) async {
            phone(tester, width, scale);
            await pumpSettings(tester, locale);
            expectTidy(tester);
          },
        );
      }
    }
  }

  testWidgets('the English Calendar row stacks at 320 dp', (tester) async {
    phone(tester, 320, 1);
    await pumpSettings(tester, const Locale('en'));
    final calendar = find.ancestor(
      of: find.text('Calendar'),
      matching: rows(),
    );
    expect(inline(tester, calendar), isFalse);
    // Full width below the title.
    final control = find.descendant(
      of: calendar,
      matching: find.byWidgetPredicate((w) => w is SegmentedControl),
    );
    expect(tester.getSize(control).width, 320 - 2 * 20 - 2 * 14);
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        'settings rows stay on one line at 480 dp, '
        '${locale.languageCode}, text scale $scale',
        (tester) async {
          phone(tester, 480, scale);
          await pumpSettings(tester, locale);
          expectTidy(tester);
          for (var i = 0; i < 4; i++) {
            expect(inline(tester, rows().at(i)), isTrue);
          }
        },
      );
    }
  }

  testWidgets('an action stays beside the title when segments stack', (
    tester,
  ) async {
    phone(tester, 320, 1.3);
    var scope = 1;
    await pumpWrapped(
      tester,
      Padding(
        padding: const EdgeInsets.all(20),
        child: ListCard(
          children: [
            StatefulBuilder(
              builder: (context, setState) => SegmentedRow<int>(
                title: 'الجمعة ٢٥ ديسمبر',
                subtitle: 'مرة واحدة',
                width: 150,
                segments: const [Segment(1, 'الكل'), Segment(2, 'الجديد فقط')],
                selected: scope,
                onChanged: (v) => setState(() => scope = v),
                action: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {},
                ),
              ),
            ),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final title = tester.getRect(find.text('الجمعة ٢٥ ديسمبر'));
    final action = tester.getRect(find.byType(IconButton));
    final control = tester.getRect(find.byType(SegmentedControl<int>));
    expect(action.top, lessThan(title.bottom));
    expect(control.top, greaterThanOrEqualTo(action.bottom - 8));
    await tester.tap(find.text('الجديد فقط'));
    await tester.pump();
    expect(scope, 2);
  });
}
