import '../calendar/hijri.dart';
import '../json.dart';

/// On which days a rule produces a task.
sealed class Cadence {
  const Cadence();

  /// Whether the cadence includes [day] (rest days are evaluated separately).
  bool matches(CalendarDay day);

  /// JSON representation.
  Json toJson();

  /// Parses a cadence; throws a [FormatException] if invalid.
  static Cadence fromJson(Json json) => switch (field<String>(json, 'type')) {
    'daily' => const DailyCadence(),
    'weekdays' => WeekdaysCadence(_intSet(json, 'weekdays', 7)),
    'monthDays' => MonthDaysCadence(
      _intSet(json, 'days', 31),
      calendar: enumField(json, 'calendar', CalendarSystem.values),
    ),
    final type => throw FormatException('Unknown cadence', type),
  };

  static Set<int> _intSet(Json json, String key, int max) {
    final values = {
      for (final v in field<List<dynamic>>(json, key))
        if (v is int && v >= 1 && v <= max)
          v
        else
          throw FormatException('Invalid "$key" value', v),
    };
    if (values.isEmpty) throw FormatException('"$key" is empty', json);
    return values;
  }
}

/// Every day.
final class DailyCadence extends Cadence {
  /// Creates the cadence.
  const DailyCadence();

  @override
  bool matches(CalendarDay day) => true;

  @override
  Json toJson() => {'type': 'daily'};

  @override
  bool operator ==(Object other) => other is DailyCadence;

  @override
  int get hashCode => 'daily'.hashCode;
}

/// Specific weekdays (ISO: Monday = 1 ... Sunday = 7, Friday = 5).
final class WeekdaysCadence extends Cadence {
  /// Creates the cadence.
  const WeekdaysCadence(this.weekdays);

  /// ISO weekdays included.
  final Set<int> weekdays;

  @override
  bool matches(CalendarDay day) => weekdays.contains(day.date.weekday);

  @override
  Json toJson() => {'type': 'weekdays', 'weekdays': weekdays.toList()..sort()};

  @override
  bool operator ==(Object other) =>
      other is WeekdaysCadence &&
      other.weekdays.length == weekdays.length &&
      other.weekdays.containsAll(weekdays);

  @override
  int get hashCode =>
      Object.hash('weekdays', Object.hashAllUnordered(weekdays));
}

/// Specific days of the month in a calendar. A day that a month does not
/// have (e.g. 31, or 30 in a 29-day Hijri month) is simply not matched in
/// that month.
final class MonthDaysCadence extends Cadence {
  /// Creates the cadence.
  const MonthDaysCadence(this.days, {this.calendar = CalendarSystem.gregorian});

  /// Days of month included.
  final Set<int> days;

  /// Calendar the days refer to.
  final CalendarSystem calendar;

  @override
  bool matches(CalendarDay day) => days.contains(day.dayOfMonth(calendar));

  @override
  Json toJson() => {
    'type': 'monthDays',
    'days': days.toList()..sort(),
    'calendar': calendar.name,
  };

  @override
  bool operator ==(Object other) =>
      other is MonthDaysCadence &&
      other.calendar == calendar &&
      other.days.length == days.length &&
      other.days.containsAll(days);

  @override
  int get hashCode =>
      Object.hash('monthDays', calendar, Object.hashAllUnordered(days));
}
