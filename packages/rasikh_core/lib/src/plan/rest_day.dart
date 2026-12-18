import '../calendar/hijri.dart';
import '../calendar/local_date.dart';
import '../json.dart';

/// What a rest day pauses.
enum RestScope {
  /// Everything (new memorization and all revision).
  all,

  /// New memorization only; revision continues.
  newOnly,
}

/// A rest-day entry of a plan.
final class RestDay {
  /// Creates a rest-day entry.
  const RestDay({
    required this.id,
    required this.kind,
    this.scope = RestScope.all,
  });

  /// Parses a rest day; throws a [FormatException] if invalid.
  factory RestDay.fromJson(Json json) => RestDay(
    id: field<String>(json, 'id'),
    kind: RestKind.fromJson(objectField(json, 'kind')),
    scope: enumField(json, 'scope', RestScope.values),
  );

  /// Stable identifier.
  final String id;

  /// Which dates this entry matches.
  final RestKind kind;

  /// What it pauses.
  final RestScope scope;

  /// JSON representation.
  Json toJson() => {'id': id, 'kind': kind.toJson(), 'scope': scope.name};

  @override
  bool operator ==(Object other) =>
      other is RestDay &&
      other.id == id &&
      other.kind == kind &&
      other.scope == scope;

  @override
  int get hashCode => Object.hash(id, kind, scope);
}

/// The dates a rest-day entry matches.
sealed class RestKind {
  const RestKind();

  /// Whether [day] is a rest day under this entry.
  bool matches(CalendarDay day);

  /// JSON representation.
  Json toJson();

  /// Parses a rest kind; throws a [FormatException] if invalid.
  static RestKind fromJson(Json json) => switch (field<String>(json, 'type')) {
    'weekday' => WeekdayRest(_inRange(json, 'weekday', 1, 7)),
    'date' => DateRest(dateField(json, 'date')),
    'dateRange' => DateRangeRest(
      dateField(json, 'from'),
      dateField(json, 'to'),
    ),
    'monthDay' => MonthDayRest(
      _inRange(json, 'day', 1, 31),
      calendar: enumField(json, 'calendar', CalendarSystem.values),
    ),
    'hijriAnnual' => HijriAnnualRest(
      month: _inRange(json, 'month', 1, 12),
      fromDay: _inRange(json, 'fromDay', 1, 30),
      toDay: _inRange(json, 'toDay', 1, 30),
    ),
    final type => throw FormatException('Unknown rest kind', type),
  };

  static int _inRange(Json json, String key, int min, int max) {
    final value = field<int>(json, key);
    if (value < min || value > max) {
      throw FormatException('"$key" out of range', value);
    }
    return value;
  }
}

/// Every week on an ISO [weekday] (Monday = 1 ... Sunday = 7).
final class WeekdayRest extends RestKind {
  /// Creates the entry.
  const WeekdayRest(this.weekday);

  /// ISO weekday.
  final int weekday;

  @override
  bool matches(CalendarDay day) => day.date.weekday == weekday;

  @override
  Json toJson() => {'type': 'weekday', 'weekday': weekday};

  @override
  bool operator ==(Object other) =>
      other is WeekdayRest && other.weekday == weekday;

  @override
  int get hashCode => Object.hash('weekday', weekday);
}

/// A single [date] (also used for "rest today").
final class DateRest extends RestKind {
  /// Creates the entry.
  const DateRest(this.date);

  /// The rest date.
  final LocalDate date;

  @override
  bool matches(CalendarDay day) => day.date == date;

  @override
  Json toJson() => {'type': 'date', 'date': date.toIso()};

  @override
  bool operator ==(Object other) => other is DateRest && other.date == date;

  @override
  int get hashCode => Object.hash('date', date);
}

/// Every date from [from] to [to], inclusive.
final class DateRangeRest extends RestKind {
  /// Creates the entry.
  const DateRangeRest(this.from, this.to);

  /// First rest date.
  final LocalDate from;

  /// Last rest date.
  final LocalDate to;

  @override
  bool matches(CalendarDay day) => day.date >= from && day.date <= to;

  @override
  Json toJson() => {
    'type': 'dateRange',
    'from': from.toIso(),
    'to': to.toIso(),
  };

  @override
  bool operator ==(Object other) =>
      other is DateRangeRest && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash('dateRange', from, to);
}

/// The same [day] of every month in [calendar]. Months without that day
/// have no rest under this entry.
final class MonthDayRest extends RestKind {
  /// Creates the entry.
  const MonthDayRest(this.day, {this.calendar = CalendarSystem.gregorian});

  /// Day of month.
  final int day;

  /// Calendar the day refers to.
  final CalendarSystem calendar;

  @override
  bool matches(CalendarDay day) => day.dayOfMonth(calendar) == this.day;

  @override
  Json toJson() => {'type': 'monthDay', 'day': day, 'calendar': calendar.name};

  @override
  bool operator ==(Object other) =>
      other is MonthDayRest && other.day == day && other.calendar == calendar;

  @override
  int get hashCode => Object.hash('monthDay', day, calendar);
}

/// Every Hijri year, days [fromDay]..[toDay] of Hijri [month]
/// (e.g. Ramadan = month 9, or Eid al-Fitr = month 10, days 1..3).
final class HijriAnnualRest extends RestKind {
  /// Creates the entry.
  const HijriAnnualRest({
    required this.month,
    required this.fromDay,
    required this.toDay,
  });

  /// Hijri month, 1..12.
  final int month;

  /// First day (inclusive).
  final int fromDay;

  /// Last day (inclusive).
  final int toDay;

  @override
  bool matches(CalendarDay day) {
    final h = day.hijri;
    return h != null && h.month == month && h.day >= fromDay && h.day <= toDay;
  }

  @override
  Json toJson() => {
    'type': 'hijriAnnual',
    'month': month,
    'fromDay': fromDay,
    'toDay': toDay,
  };

  @override
  bool operator ==(Object other) =>
      other is HijriAnnualRest &&
      other.month == month &&
      other.fromDay == fromDay &&
      other.toDay == toDay;

  @override
  int get hashCode => Object.hash('hijriAnnual', month, fromDay, toDay);
}
