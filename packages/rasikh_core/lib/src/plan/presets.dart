import '../calendar/local_date.dart';
import 'cadence.dart';
import 'plan.dart';
import 'rule.dart';
import 'selector.dart';
import 'sizing.dart';

/// Built-in plan templates.
///
/// Rule ids are derived from the plan id (`<planId>.<suffix>`) so they are
/// unique as long as plan ids are.
enum PlanPreset {
  /// 5 ayahs a day; near revision of the last 3 memorization days daily and
  /// the last 7 calendar days on Fridays; 30-day rotation over established
  /// material.
  starter,

  /// 1 page a day; near revision of the last 20 pages daily; 20 pages a day
  /// of rotation over established material.
  sabaqSabqiManzil,

  /// No new memorization; everything memorized revised every 7 days.
  weeklyKhatm,

  /// No new memorization; everything memorized revised every 30 days.
  monthlyKhatm,

  /// Empty plan to fill in.
  custom;

  /// Builds a plan from this preset. Defaults: missed policy shift,
  /// boundary surah, no rest days.
  Plan build({
    required String id,
    required String name,
    required LocalDate createdAt,
  }) {
    Rule rule(
      String suffix,
      Selector selector, {
      Cadence? cadence,
      Sizing? sizing,
    }) => Rule(
      id: '$id.$suffix',
      selector: selector,
      cadence: cadence ?? const DailyCadence(),
      sizing: sizing,
      createdAt: createdAt,
    );

    final (newTrack, rules) = switch (this) {
      starter => (
        const NewTrack(enabled: true, unit: AmountUnit.ayahs, value: 5),
        [
          rule('near', const MemDaysSelector(3)),
          rule(
            'weekly',
            const CalDaysSelector(7),
            cadence: const WeekdaysCadence({DateTime.friday}),
          ),
          rule(
            'rotation',
            const EstablishedSelector(),
            sizing: const FixedCycle(30),
          ),
        ],
      ),
      sabaqSabqiManzil => (
        const NewTrack(enabled: true, unit: AmountUnit.pages, value: 1),
        [
          rule('near', const LastPagesSelector(20)),
          rule(
            'rotation',
            const EstablishedSelector(),
            sizing: const FixedAmount(20),
          ),
        ],
      ),
      weeklyKhatm => (
        NewTrack.disabled,
        [
          rule(
            'rotation',
            const AllMemorizedSelector(),
            sizing: const FixedCycle(7),
          ),
        ],
      ),
      monthlyKhatm => (
        NewTrack.disabled,
        [
          rule(
            'rotation',
            const AllMemorizedSelector(),
            sizing: const FixedCycle(30),
          ),
        ],
      ),
      custom => (NewTrack.disabled, <Rule>[]),
    };
    return Plan(
      id: id,
      name: name,
      newTrack: newTrack,
      rules: rules,
      createdAt: createdAt,
    );
  }
}
