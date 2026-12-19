import 'package:rasikh_core/rasikh_core.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/format/digits.dart';
import '../../shared/format/plan_text.dart';
import '../../shared/format/ranges.dart';

/// Plain-language wording of plan parts: cadences, rules, rest days.
extension PlanWording on AppLocalizations {
  /// Joins items as a list ending in "and", e.g. «أحد وثلاثاء وخميس».
  String joinAnd(List<String> items) {
    if (items.length <= 1) return items.join();
    return items.sublist(0, items.length - 1).join(listAndSeparator) +
        listAndLast +
        items.last;
  }

  /// ISO weekdays in week order starting at [weekStart].
  static List<int> orderedWeekdays(Iterable<int> days, int weekStart) =>
      days.toList()
        ..sort((a, b) => ((a - weekStart) % 7).compareTo((b - weekStart) % 7));

  /// When a cadence applies, e.g. «كل يوم», «كل جمعة» or «يوم ١ و١٥ من كل
  /// شهر هجري».
  String cadencePhrase(Cadence cadence, DigitStyle digits, int weekStart) =>
      switch (cadence) {
        DailyCadence() => cadenceDaily,
        WeekdaysCadence(:final weekdays) => everyWeekdays(
          joinAnd([
            for (final d in orderedWeekdays(weekdays, weekStart))
              weekdayIndefinite(d.toString()),
          ]),
        ),
        MonthDaysCadence(:final days, :final calendar) => monthDaysPhrase(
          joinAnd([
            for (final d in days.toList()..sort()) formatInt(d, digits),
          ]),
          calendar == CalendarSystem.hijri ? calendarHijri : calendarGregorian,
        ),
      };

  /// [text] with its first letter capitalized (no change in Arabic).
  String capitalized(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  /// What material a rule covers, as a short title.
  String ruleTitle(Rule rule, RangeFormatter fmt) => switch (rule.selector) {
    EstablishedSelector() => poolEstablished,
    AllMemorizedSelector() => poolAllMemorized,
    FixedRangeSelector(:final ranges) => fmt.ranges(ranges),
    final s => capitalized(nearSelector(s, fmt.digits)!),
  };

  /// How much a rotation revises, e.g. «دورة كل ٣٠ يومًا».
  String sizingPhrase(Sizing sizing, DigitStyle digits, RangeFormatter fmt) =>
      switch (sizing) {
        FixedCycle(:final days) => sizingCycle(days, formatInt(days, digits)),
        FixedAmount(:final pages) => sizingAmount(
          fmt.pageCount(pages.toDouble()),
        ),
      };

  /// The second line of a rule row: cadence and kind, or sizing.
  String ruleSubtitle(Rule rule, RangeFormatter fmt, int weekStart) {
    final cadence = cadencePhrase(rule.cadence, fmt.digits, weekStart);
    if (rule.kind == RuleKind.near) return ruleNearSubtitle(cadence);
    final sizing = sizingPhrase(rule.sizing!, fmt.digits, fmt);
    return capitalized(
      rule.cadence is DailyCadence ? sizing : twoParts(sizing, cadence),
    );
  }

  /// A clause of the summary for a near rule, e.g. «راجع ما حفظته في آخر
  /// ٣ أيام حفظ».
  String nearClause(Selector selector, DigitStyle digits) {
    final phrase = nearSelector(selector, digits)!;
    return selector is LastPagesSelector
        ? summaryRevisePages(phrase)
        : summaryReviseDays(phrase);
  }

  /// A rest-day entry, e.g. «كل اثنين» or a date.
  String restKindTitle(
    RestKind kind,
    String Function(LocalDate) date,
    DigitStyle digits,
    int weekStart,
  ) {
    String n(int v) => formatInt(v, digits);
    return switch (kind) {
      WeekdayRest(:final weekday) => everyWeekdays(
        weekdayIndefinite(weekday.toString()),
      ),
      DateRest(date: final d) => date(d),
      DateRangeRest(:final from, :final to) => dateSpan(date(from), date(to)),
      MonthDayRest(:final day, :final calendar) => monthDaysPhrase(
        n(day),
        calendar == CalendarSystem.hijri ? calendarHijri : calendarGregorian,
      ),
      HijriAnnualRest(:final month, :final fromDay, :final toDay) =>
        fromDay == toDay
            ? dayMonth(n(fromDay), hijriMonth(month.toString()))
            : hijriDaySpan(n(fromDay), n(toDay), hijriMonth(month.toString())),
    };
  }

  /// How often a rest-day entry repeats.
  String restKindRepeat(RestKind kind) => switch (kind) {
    WeekdayRest() => restWeekly,
    DateRest() || DateRangeRest() => restOnce,
    MonthDayRest() => restMonthly,
    HijriAnnualRest() => restYearly,
  };

  /// A missed-day policy name.
  String missedPolicyName(MissedPolicy policy) => switch (policy) {
    MissedPolicy.shift => missedShift,
    MissedPolicy.spread => missedSpread,
    MissedPolicy.skip => missedSkip,
  };

  String missedPolicyHint(MissedPolicy policy) => switch (policy) {
    MissedPolicy.shift => missedShiftHint,
    MissedPolicy.spread => missedSpreadHint,
    MissedPolicy.skip => missedSkipHint,
  };

  String boundaryName(Boundary boundary) => switch (boundary) {
    Boundary.ayah => boundaryAyah,
    Boundary.page => boundaryPage,
    Boundary.rub => boundaryRub,
    Boundary.hizb => boundaryHizb,
    Boundary.surah => boundarySurah,
  };

  String boundaryHint(Boundary boundary) => switch (boundary) {
    Boundary.ayah => boundaryAyahHint,
    Boundary.page => boundaryPageHint,
    Boundary.rub => boundaryRubHint,
    Boundary.hizb => boundaryHizbHint,
    Boundary.surah => boundarySurahHint,
  };
}
