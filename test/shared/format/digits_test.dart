import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/shared/format/digits.dart';

void main() {
  group('applyDigitStyle', () {
    test('converts every Western digit to Arabic-Indic', () {
      expect(
        applyDigitStyle('0123456789', DigitStyle.arabicIndic),
        '٠١٢٣٤٥٦٧٨٩',
      );
    });

    test('keeps non-digit characters', () {
      expect(
        applyDigitStyle('الملك 13–22، ص 562', DigitStyle.arabicIndic),
        'الملك ١٣–٢٢، ص ٥٦٢',
      );
    });

    test('western style leaves input unchanged', () {
      expect(applyDigitStyle('ص 562', DigitStyle.western), 'ص 562');
    });

    test('empty string', () {
      expect(applyDigitStyle('', DigitStyle.arabicIndic), '');
    });
  });

  test('formatInt', () {
    expect(formatInt(604, DigitStyle.arabicIndic), '٦٠٤');
    expect(formatInt(-7, DigitStyle.arabicIndic), '-٧');
    expect(formatInt(6236, DigitStyle.western), '6236');
  });

  test('digitStyleProvider defaults to Arabic-Indic and can be changed', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(digitStyleProvider), DigitStyle.arabicIndic);
    container.read(digitStyleProvider.notifier).set(DigitStyle.western);
    expect(container.read(digitStyleProvider), DigitStyle.western);
  });
}
