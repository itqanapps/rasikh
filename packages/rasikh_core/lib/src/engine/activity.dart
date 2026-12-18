import '../calendar/hijri.dart';
import '../calendar/local_date.dart';
import '../plan/plan.dart';
import '../plan/rest_day.dart';
import '../plan/rule.dart';

/// Rest and activity questions about days, for one plan.
final class Activity {
  /// Creates the helper for [plan] with the user's [hijriOffset].
  Activity(this.plan, {this.hijriOffset = 0});

  /// The plan whose rules and rest days are evaluated.
  final Plan plan;

  /// User adjustment for Hijri dates.
  final int hijriOffset;

  final _restCache = <LocalDate, RestScope?>{};

  /// What is paused on [date]: [RestScope.all] if any matching rest day
  /// pauses everything, else [RestScope.newOnly] if any matches, else null.
  RestScope? restScope(LocalDate date) => _restCache.putIfAbsent(date, () {
    final day = CalendarDay(date, hijriOffset: hijriOffset);
    RestScope? scope;
    for (final rest in plan.restDays) {
      if (!rest.kind.matches(day)) continue;
      if (rest.scope == RestScope.all) return RestScope.all;
      scope = RestScope.newOnly;
    }
    return scope;
  });

  /// Whether [rule] produces a task on [date]: it is in effect, its cadence
  /// matches and the day is not a full rest day.
  bool isActive(Rule rule, LocalDate date) =>
      date >= rule.createdAt &&
      rule.cadence.matches(CalendarDay(date, hijriOffset: hijriOffset)) &&
      restScope(date) != RestScope.all;

  /// Number of days in `[from, to]` on which [rule] is active.
  int activeDays(Rule rule, LocalDate from, LocalDate to) {
    var count = 0;
    for (var d = from; d <= to; d = d.addDays(1)) {
      if (isActive(rule, d)) count++;
    }
    return count;
  }

  /// The date on which [rule] reaches its [n]th active day counting from
  /// [from], or null if that does not happen within [limit] days.
  LocalDate? nthActiveDay(
    Rule rule,
    LocalDate from,
    int n, {
    int limit = 3660,
  }) {
    var count = 0;
    for (var i = 0; i < limit; i++) {
      final d = from.addDays(i);
      if (isActive(rule, d) && ++count >= n) return d;
    }
    return null;
  }
}
