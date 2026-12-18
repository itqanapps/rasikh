import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:rasikh_core/rasikh_core.dart';

/// The answers collected by first-run setup, turned into a plan and
/// `Imported` events at the end.
class OnboardingDraft {
  const OnboardingDraft({
    this.juz = const {},
    this.surahs = const {},
    this.custom = const [],
    this.strength = Strength.solid,
    this.memorizeNew,
    this.unit = AmountUnit.ayahs,
    this.amount = 5,
    this.startAt,
    this.preset = PlanPreset.starter,
    this.restWeekdays = const {},
    this.notificationsEnabled = true,
    this.notificationTime = const TimeOfDay(hour: 20, minute: 0),
  });

  /// Juz numbers (1..30) memorized already.
  final Set<int> juz;

  /// Surah numbers (1..114) memorized already.
  final Set<int> surahs;

  /// Other ranges memorized already (by pages or ayahs).
  final List<AyahRange> custom;

  /// How well the imported material is known.
  final Strength strength;

  /// Whether to memorize new material; null keeps the preset's default.
  final bool? memorizeNew;
  final AmountUnit unit;
  final int amount;

  /// Where new memorization starts; null for the first unmemorized ayah.
  final int? startAt;

  final PlanPreset preset;

  /// ISO weekdays that are rest days.
  final Set<int> restWeekdays;

  final bool notificationsEnabled;
  final TimeOfDay notificationTime;

  /// Everything marked as memorized already.
  RangeSet get imported => RangeSet([
    for (final j in juz) madaniLayout.unitRange(QuranDivision.juz, j),
    for (final s in surahs) Quran.surah(s).range,
    ...custom,
  ]);

  OnboardingDraft copyWith({
    Set<int>? juz,
    Set<int>? surahs,
    List<AyahRange>? custom,
    Strength? strength,
    bool? memorizeNew,
    AmountUnit? unit,
    int? amount,
    int? startAt,
    PlanPreset? preset,
    Set<int>? restWeekdays,
    bool? notificationsEnabled,
    TimeOfDay? notificationTime,
  }) => OnboardingDraft(
    juz: juz ?? this.juz,
    surahs: surahs ?? this.surahs,
    custom: custom ?? this.custom,
    strength: strength ?? this.strength,
    memorizeNew: memorizeNew ?? this.memorizeNew,
    unit: unit ?? this.unit,
    amount: amount ?? this.amount,
    startAt: startAt ?? this.startAt,
    preset: preset ?? this.preset,
    restWeekdays: restWeekdays ?? this.restWeekdays,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    notificationTime: notificationTime ?? this.notificationTime,
  );

  /// The plan for [preset] (default: the chosen one) with the answers
  /// applied: new memorization (if answered) and weekday rest days.
  Plan buildPlan({
    required String id,
    required String name,
    required LocalDate today,
    PlanPreset? preset,
  }) {
    final base = (preset ?? this.preset).build(
      id: id,
      name: name,
      createdAt: today,
    );
    final newTrack = switch (memorizeNew) {
      null => base.newTrack,
      false => NewTrack.disabled,
      true => NewTrack(
        enabled: true,
        unit: unit,
        value: amount,
        startAt: startAt,
      ),
    };
    return base.copyWith(
      newTrack: newTrack,
      restDays: [
        for (final d in restWeekdays.toList()..sort())
          RestDay(id: '$id.rest$d', kind: WeekdayRest(d)),
      ],
    );
  }

  /// One `Imported` event per range of [imported], dated [today].
  List<Event> importEvents(
    LocalDate today, {
    required String Function() newId,
    DateTime? now,
  }) {
    final at = (now ?? DateTime.now()).toUtc();
    return [
      for (final (i, range) in imported.ranges.indexed)
        Imported(
          id: newId(),
          date: today,
          createdAt: at.add(Duration(microseconds: i)),
          range: range,
          strength: strength,
        ),
    ];
  }

  /// A typical day of [preset] with these answers: the busiest of the
  /// first [days] projected days (the earliest if several).
  DayPlan typicalDay(PlanPreset preset, LocalDate today, {int days = 10}) {
    final plan = buildPlan(
      id: 'preview',
      name: '',
      today: today,
      preset: preset,
    );
    final projected = projectDays(plan, _previewEvents(today), today, days);
    var best = projected.first;
    for (final day in projected) {
      if (day.tasks.length > best.tasks.length) best = day;
    }
    return best;
  }

  /// The first new-memorization suggestion with these answers, or null if
  /// everything is memorized.
  Task? firstNewTask(LocalDate today) {
    final plan = copyWith(memorizeNew: true).buildPlan(
      id: 'preview',
      name: '',
      today: today,
      preset: PlanPreset.custom,
    );
    return buildDayPlan(
      plan,
      _previewEvents(today),
      today,
    ).taskFor(Track.newMemorization);
  }

  List<Event> _previewEvents(LocalDate today) {
    var serial = 0;
    return importEvents(
      today,
      newId: () => 'preview-${serial++}',
      now: DateTime.utc(2000),
    );
  }
}
