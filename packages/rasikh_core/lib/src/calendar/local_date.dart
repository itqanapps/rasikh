/// A calendar date (Gregorian) without time or time zone.
final class LocalDate implements Comparable<LocalDate> {
  /// Creates a date; throws an [ArgumentError] if it does not exist.
  factory LocalDate(int year, int month, int day) {
    final utc = DateTime.utc(year, month, day);
    if (utc.year != year || utc.month != month || utc.day != day) {
      throw ArgumentError('Invalid date: $year-$month-$day');
    }
    return LocalDate._(year, month, day);
  }

  /// The calendar date of [dateTime] (its own year/month/day fields).
  factory LocalDate.fromDateTime(DateTime dateTime) =>
      LocalDate._(dateTime.year, dateTime.month, dateTime.day);

  /// The date [days] days after 1970-01-01.
  factory LocalDate.fromEpochDay(int days) => LocalDate.fromDateTime(
    DateTime.fromMillisecondsSinceEpoch(days * _msPerDay, isUtc: true),
  );

  /// Parses an ISO date `yyyy-MM-dd`; throws a [FormatException] otherwise.
  factory LocalDate.parse(String iso) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (m == null) throw FormatException('Invalid ISO date', iso);
    try {
      return LocalDate(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    } on ArgumentError {
      throw FormatException('Invalid ISO date', iso);
    }
  }

  const LocalDate._(this.year, this.month, this.day);

  static const _msPerDay = 86400000;

  /// Year.
  final int year;

  /// Month, 1..12.
  final int month;

  /// Day of month, 1..31.
  final int day;

  /// Days since 1970-01-01.
  int get epochDay =>
      DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ _msPerDay;

  /// ISO weekday: Monday = 1 ... Sunday = 7 (Friday = 5).
  int get weekday => DateTime.utc(year, month, day).weekday;

  /// The date [days] days later (earlier if negative).
  LocalDate addDays(int days) => LocalDate.fromEpochDay(epochDay + days);

  /// Number of days from [other] to this date (positive if this is later).
  int difference(LocalDate other) => epochDay - other.epochDay;

  /// Whether this date is before [other].
  bool operator <(LocalDate other) => compareTo(other) < 0;

  /// Whether this date is before or equal to [other].
  bool operator <=(LocalDate other) => compareTo(other) <= 0;

  /// Whether this date is after [other].
  bool operator >(LocalDate other) => compareTo(other) > 0;

  /// Whether this date is after or equal to [other].
  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  /// ISO representation `yyyy-MM-dd`.
  String toIso() =>
      '${year.toString().padLeft(4, '0')}-${_two(month)}-${_two(day)}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}
