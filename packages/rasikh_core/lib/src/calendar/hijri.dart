import 'package:hijri/hijri_calendar.dart';

import 'local_date.dart';

/// Calendar systems a user can express recurring dates in.
enum CalendarSystem {
  /// Gregorian calendar.
  gregorian,

  /// Hijri calendar (Umm al-Qura).
  hijri,
}

/// A Hijri (Umm al-Qura) date.
///
/// Conversion is supported for 1356 AH to 1500 AH (1937 to 2077 CE). The
/// user's adjustment ([offset], usually -2..+2 days) shifts the Hijri date
/// relative to the Gregorian one.
final class HijriDate {
  /// Creates a Hijri date from its parts (not validated).
  const HijriDate(this.year, this.month, this.day);

  /// The Hijri date of [date], shifted by [offset] days.
  ///
  /// Throws an [ArgumentError] outside the supported range.
  factory HijriDate.fromLocalDate(LocalDate date, {int offset = 0}) {
    final shifted = date.addDays(offset);
    final h = HijriCalendar.fromDate(
      DateTime(shifted.year, shifted.month, shifted.day),
    );
    return HijriDate(h.hYear, h.hMonth, h.hDay);
  }

  /// Like [HijriDate.fromLocalDate] but returns null outside the supported
  /// range.
  static HijriDate? tryFromLocalDate(LocalDate date, {int offset = 0}) {
    try {
      return HijriDate.fromLocalDate(date, offset: offset);
    } on ArgumentError {
      return null;
    }
  }

  /// Hijri year.
  final int year;

  /// Hijri month, 1..12 (9 = Ramadan).
  final int month;

  /// Day of month, 1..30.
  final int day;

  /// The Gregorian date on which this Hijri date falls, given the same
  /// [offset] used for [HijriDate.fromLocalDate].
  LocalDate toLocalDate({int offset = 0}) {
    final g = HijriCalendar().hijriToGregorian(year, month, day);
    return LocalDate(g.year, g.month, g.day).addDays(-offset);
  }

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'HijriDate($year-$month-$day)';
}

/// A date with its Hijri counterpart computed once, used to evaluate
/// recurring rules (cadences and rest days).
final class CalendarDay {
  /// Creates the day for [date] with the user's Hijri [hijriOffset].
  CalendarDay(this.date, {this.hijriOffset = 0});

  /// Gregorian date.
  final LocalDate date;

  /// User adjustment applied to Hijri conversion.
  final int hijriOffset;

  /// The Hijri date, or null if outside the supported range.
  late final HijriDate? hijri = HijriDate.tryFromLocalDate(
    date,
    offset: hijriOffset,
  );

  /// Day of month in [calendar], or null if unavailable.
  int? dayOfMonth(CalendarSystem calendar) => switch (calendar) {
    CalendarSystem.gregorian => date.day,
    CalendarSystem.hijri => hijri?.day,
  };
}
