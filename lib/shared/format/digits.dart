import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How numbers are displayed.
enum DigitStyle {
  /// Arabic-Indic digits: ٠١٢٣٤٥٦٧٨٩ (default).
  arabicIndic,

  /// Western digits: 0123456789.
  western,
}

const _arabicIndicDigits = '٠١٢٣٤٥٦٧٨٩';

/// Returns [input] with Western digits rendered in [style].
///
/// Only the digits 0-9 are replaced; all other characters are kept as is.
String applyDigitStyle(String input, DigitStyle style) {
  if (style == DigitStyle.western) return input;
  final out = StringBuffer();
  for (final unit in input.codeUnits) {
    final digit = unit - 0x30;
    if (digit >= 0 && digit <= 9) {
      out.write(_arabicIndicDigits[digit]);
    } else {
      out.writeCharCode(unit);
    }
  }
  return out.toString();
}

/// Formats an integer in [style], without grouping separators.
String formatInt(int value, DigitStyle style) =>
    applyDigitStyle(value.toString(), style);

/// The current digit style. Defaults to Arabic-Indic; later backed by
/// the settings repository.
final digitStyleProvider = NotifierProvider<DigitStyleNotifier, DigitStyle>(
  DigitStyleNotifier.new,
);

class DigitStyleNotifier extends Notifier<DigitStyle> {
  @override
  DigitStyle build() => DigitStyle.arabicIndic;

  void set(DigitStyle style) => state = style;
}
