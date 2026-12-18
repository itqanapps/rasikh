import 'package:intl/intl.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import 'digits.dart';

/// Formats dates in the user's calendar setting: Hijri (default),
/// Gregorian, or both with the prominent calendar first.
///
/// Weekday and Gregorian month names come from `intl`, so its date symbols
/// must be loaded (the Material localizations do this in the app).
class DateFormatter {
  /// Creates a formatter.
  const DateFormatter({
    required this.l10n,
    required this.digits,
    this.display = CalendarDisplay.hijri,
    this.primary = CalendarSystem.hijri,
    this.hijriOffset = 0,
  });

  /// A formatter configured from [settings].
  factory DateFormatter.fromSettings(
    AppLocalizations l10n,
    AppSettings settings,
  ) => DateFormatter(
    l10n: l10n,
    digits: settings.digits,
    display: settings.calendarDisplay,
    primary: settings.primaryCalendar,
    hijriOffset: settings.hijriOffset,
  );

  final AppLocalizations l10n;
  final DigitStyle digits;
  final CalendarDisplay display;

  /// The calendar shown first (large) when [display] is both.
  final CalendarSystem primary;

  /// User adjustment of the Hijri date, in days.
  final int hijriOffset;

  String get _locale => l10n.localeName;
  String _n(int value) => formatInt(value, digits);

  /// The calendars to show, prominent first. Falls back to Gregorian when
  /// the Hijri date is outside the supported range.
  List<CalendarSystem> _calendars(LocalDate date) {
    final list = switch (display) {
      CalendarDisplay.hijri => [CalendarSystem.hijri],
      CalendarDisplay.gregorian => [CalendarSystem.gregorian],
      CalendarDisplay.both =>
        primary == CalendarSystem.hijri
            ? [CalendarSystem.hijri, CalendarSystem.gregorian]
            : [CalendarSystem.gregorian, CalendarSystem.hijri],
    };
    if (_hijri(date) == null) return [CalendarSystem.gregorian];
    return list;
  }

  HijriDate? _hijri(LocalDate date) =>
      HijriDate.tryFromLocalDate(date, offset: hijriOffset);

  DateTime _dt(LocalDate date) => DateTime(date.year, date.month, date.day);

  /// The full weekday name, e.g. «الجمعة».
  String weekday(LocalDate date) =>
      DateFormat('EEEE', _locale).format(_dt(date));

  /// A short weekday label for the day strip, e.g. «ج» or «Fri».
  String weekdayShort(LocalDate date) =>
      DateFormat(l10n.weekdayShortPattern, _locale).format(_dt(date));

  /// Day and month (and year if [withYear]) in [calendar].
  String _inCalendar(
    LocalDate date,
    CalendarSystem calendar, {
    required bool withYear,
  }) {
    if (calendar == CalendarSystem.hijri) {
      final h = _hijri(date)!;
      final month = l10n.hijriMonth(h.month.toString());
      return withYear
          ? l10n.dayMonthYear(_n(h.day), month, _n(h.year))
          : l10n.dayMonth(_n(h.day), month);
    }
    final month = DateFormat('MMMM', _locale).format(_dt(date));
    return withYear
        ? l10n.dayMonthYear(_n(date.day), month, _n(date.year))
        : l10n.dayMonth(_n(date.day), month);
  }

  String _dates(LocalDate date, {required bool withYear}) {
    final parts = [
      for (final c in _calendars(date))
        _inCalendar(date, c, withYear: withYear),
    ];
    return parts.length == 1 ? parts.single : l10n.twoDates(parts[0], parts[1]);
  }

  /// The date with weekday and year in every shown calendar, e.g.
  /// «الجمعة ٩ رجب ١٤٤٨، ١٨ ديسمبر ٢٠٢٦».
  String full(LocalDate date) =>
      l10n.weekdayDate(weekday(date), _dates(date, withYear: true));

  /// The date with weekday, without year, e.g. «الثلاثاء ٦ رجب».
  String short(LocalDate date) =>
      l10n.weekdayDate(weekday(date), _dates(date, withYear: false));

  /// The day of month in the prominent calendar, for the day strip.
  String dayNumber(LocalDate date) => _dayIn(date, _calendars(date).first);

  /// The day of month in the second calendar when both are shown, else
  /// null.
  String? secondaryDayNumber(LocalDate date) {
    final calendars = _calendars(date);
    return calendars.length < 2 ? null : _dayIn(date, calendars[1]);
  }

  String _dayIn(LocalDate date, CalendarSystem calendar) =>
      _n(calendar == CalendarSystem.hijri ? _hijri(date)!.day : date.day);
}
