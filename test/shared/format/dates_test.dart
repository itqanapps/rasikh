import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/l10n/app_localizations_ar.dart';
import 'package:rasikh/l10n/app_localizations_en.dart';
import 'package:rasikh/shared/format/dates.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh_core/rasikh_core.dart';

void main() {
  setUpAll(initializeDateFormatting);

  // Friday 18 December 2026 = 9 Rajab 1448 (Umm al-Qura).
  final day = LocalDate(2026, 12, 18);

  DateFormatter ar({
    CalendarDisplay display = CalendarDisplay.hijri,
    CalendarSystem primary = CalendarSystem.hijri,
    int offset = 0,
  }) => DateFormatter(
    l10n: AppLocalizationsAr(),
    digits: DigitStyle.arabicIndic,
    display: display,
    primary: primary,
    hijriOffset: offset,
  );

  test('Hijri by default', () {
    expect(ar().full(day), 'الجمعة ٩ رجب ١٤٤٨');
    expect(ar().short(day), 'الجمعة ٩ رجب');
    expect(ar().dayNumber(day), '٩');
    expect(ar().secondaryDayNumber(day), isNull);
    expect(ar().weekdayShort(day), 'ج');
  });

  test('Gregorian', () {
    final f = ar(display: CalendarDisplay.gregorian);
    expect(f.full(day), 'الجمعة ١٨ ديسمبر ٢٠٢٦');
    expect(f.dayNumber(day), '١٨');
  });

  test('both, with the prominent calendar first', () {
    final hijriFirst = ar(display: CalendarDisplay.both);
    expect(hijriFirst.full(day), 'الجمعة ٩ رجب ١٤٤٨، ١٨ ديسمبر ٢٠٢٦');
    expect(hijriFirst.dayNumber(day), '٩');
    expect(hijriFirst.secondaryDayNumber(day), '١٨');
    final gregorianFirst = ar(
      display: CalendarDisplay.both,
      primary: CalendarSystem.gregorian,
    );
    expect(gregorianFirst.full(day), 'الجمعة ١٨ ديسمبر ٢٠٢٦، ٩ رجب ١٤٤٨');
    expect(gregorianFirst.secondaryDayNumber(day), '٩');
  });

  test('Hijri offset shifts the Hijri date', () {
    expect(ar(offset: 1).full(day), 'الجمعة ١٠ رجب ١٤٤٨');
    expect(ar(offset: -1).dayNumber(day), '٨');
  });

  test('English with Western digits', () {
    final f = DateFormatter(
      l10n: AppLocalizationsEn(),
      digits: DigitStyle.western,
      display: CalendarDisplay.both,
    );
    expect(f.full(day), 'Friday, 9 Rajab 1448, 18 December 2026');
    expect(f.weekdayShort(day), 'Fri');
  });
}
