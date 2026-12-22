import 'package:rasikh_core/rasikh_core.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/format/digits.dart';
import '../../shared/format/ranges.dart';
import 'plan_wording.dart';

/// One line of the plan summary: a bold [label] («كل يوم:») and its
/// [text].
class SummaryLine {
  const SummaryLine(this.label, this.text, {this.quranLabel = false});

  final String label;
  final String text;

  /// Whether [label] is Quranic content (ranges), shown in the Quran font.
  final bool quranLabel;

  @override
  String toString() => '$label $text';
}

/// Describes [plan] in plain language, e.g. «كل يوم: احفظ نحو ٥ آيات،
/// وراجع ما حفظته في آخر ٣ أيام حفظ.».
///
/// [stepPages] gives the planned pages per day of rotation rules (by rule
/// id), when known from a projection. With [wholeQuran] memorized there is
/// nothing new to memorize, so new memorization is left out.
List<SummaryLine> summarizePlan(
  Plan plan,
  AppLocalizations l10n,
  RangeFormatter fmt, {
  int weekStart = DateTime.sunday,
  Map<String, double> stepPages = const {},
  bool wholeQuran = false,
}) {
  final digits = fmt.digits;

  // New memorization and near rules, grouped by cadence (daily first).
  final groups = <Cadence, List<String>>{};
  final track = plan.newTrack;
  if (track.enabled && !wholeQuran) {
    final amount = track.unit == AmountUnit.ayahs
        ? fmt.ayahCount(track.value)
        : fmt.pageCount(track.value.toDouble());
    groups[const DailyCadence()] = [l10n.summaryMemorize(amount)];
  }
  for (final rule in plan.rules) {
    if (rule.kind != RuleKind.near) continue;
    (groups[rule.cadence] ??= []).add(l10n.nearClause(rule.selector, digits));
  }
  final cadences = groups.keys.toList()
    ..sort((a, b) => (a is DailyCadence ? 0 : 1) - (b is DailyCadence ? 0 : 1));

  String label(Cadence c) =>
      l10n.summaryLabel(l10n.cadencePhrase(c, digits, weekStart));

  final lines = [
    for (final c in cadences)
      SummaryLine(label(c), l10n.sentence(groups[c]!.join(l10n.clauseJoin))),
  ];

  // Rotations, one line each.
  for (final rule in plan.rules) {
    if (rule.kind != RuleKind.rotation) continue;
    final pool = switch (rule.selector) {
      EstablishedSelector() => l10n.summaryPoolEstablished,
      AllMemorizedSelector() => l10n.summaryPoolAll,
      FixedRangeSelector(:final ranges) => fmt.ranges(ranges),
      _ => '',
    };
    var text = switch (rule.sizing!) {
      FixedCycle(:final days) => l10n.summaryCycle(
        days,
        formatInt(days, digits),
      ),
      FixedAmount(:final pages) => l10n.summaryAmount(
        fmt.pageCount(pages.toDouble()),
      ),
    };
    final step = stepPages[rule.id];
    if (rule.sizing is FixedCycle && step != null && step > 0) {
      text = l10n.twoParts(text, l10n.summaryAbout(fmt.pageCount(step)));
    }
    if (rule.cadence is! DailyCadence) {
      text = l10n.twoParts(
        text,
        l10n.cadencePhrase(rule.cadence, digits, weekStart),
      );
    }
    lines.add(
      SummaryLine(
        l10n.summaryLabel(pool),
        l10n.sentence(text),
        quranLabel: rule.selector is FixedRangeSelector,
      ),
    );
  }

  // Weekly rest days, grouped by scope.
  for (final scope in RestScope.values) {
    final days = [
      for (final r in plan.restDays)
        if (r.scope == scope && r.kind is WeekdayRest)
          (r.kind as WeekdayRest).weekday,
    ];
    if (days.isEmpty) continue;
    final when = l10n.everyWeekdays(
      l10n.joinAnd([
        for (final d in PlanWording.orderedWeekdays(days, weekStart))
          l10n.weekdayIndefinite(d.toString()),
      ]),
    );
    lines.add(
      SummaryLine(
        l10n.summaryLabel(when),
        l10n.sentence(
          scope == RestScope.all ? l10n.summaryRest : l10n.summaryRestNewOnly,
        ),
      ),
    );
  }
  return lines;
}
