import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:rasikh_core/rasikh_core.dart';

import 'import_portion.dart';
import 'recommendation.dart';

/// The answers collected by first-run setup, turned into a plan and
/// `Imported` events at the end.
class OnboardingDraft {
  const OnboardingDraft({
    this.portions = const {},
    this.memorizeNew,
    this.unit = AmountUnit.ayahs,
    this.amount = 5,
    this.startAt,
    this.preset = PlanPreset.starter,
    this.personalize = false,
    this.restWeekdays = const {},
    this.notificationsEnabled = true,
    this.notificationTime = const TimeOfDay(hour: 20, minute: 0),
  });

  /// What is memorized already (juz, surahs, custom ranges) and how well
  /// each is known, in the order they were picked.
  final Map<ImportPortion, Strength> portions;

  /// Juz numbers (1..30) memorized already.
  Set<int> get juz => _numbers(PortionKind.juz);

  /// Surah numbers (1..114) memorized already.
  Set<int> get surahs => _numbers(PortionKind.surah);

  /// Other ranges memorized already (by pages or ayahs).
  List<AyahRange> get custom => [
    for (final p in portions.keys)
      if (p.kind == PortionKind.range) p.custom!,
  ];

  /// The strength of every portion, or null if they differ (or there are
  /// none).
  Strength? get commonStrength {
    final all = portions.values.toSet();
    return all.length == 1 ? all.single : null;
  }

  /// How many portions have [strength].
  int countOf(Strength strength) =>
      portions.values.where((s) => s == strength).length;

  Set<int> _numbers(PortionKind kind) => {
    for (final p in portions.keys)
      if (p.kind == kind) p.number!,
  };

  /// Whether to memorize new material; null keeps the preset's default.
  /// Kept as answered while [wholeQuran], when new memorization is off
  /// anyway (see [newAnswer]).
  final bool? memorizeNew;

  /// Whether everything marked as memorized covers the whole Quran.
  bool get wholeQuran => imported.size == Quran.ayahCount;

  /// The new-memorization answer that applies: off for the whole Quran,
  /// else [memorizeNew].
  bool? get newAnswer => wholeQuran ? false : memorizeNew;
  final AmountUnit unit;
  final int amount;

  /// Where new memorization starts; null for the first unmemorized ayah.
  final int? startAt;

  /// The preset chosen under "Personalize"; used only when [personalize].
  final PlanPreset preset;

  /// Presets offered under "Personalize": revision-only ones for the whole
  /// Quran, else all of them.
  List<PlanPreset> get presets =>
      wholeQuran ? revisionPresets : PlanPreset.values;

  /// The presets without new memorization.
  static const revisionPresets = [
    PlanPreset.weeklyKhatm,
    PlanPreset.monthlyKhatm,
    PlanPreset.custom,
  ];

  /// [preset] if it is offered, else the recommended plan's preset.
  PlanPreset get chosenPreset =>
      presets.contains(preset) ? preset : recommendation.preset;

  /// Whether the user chose a preset instead of the recommended plan.
  final bool personalize;

  /// The plan recommended for these answers.
  RecommendedPlan get recommendation => recommendPlan(
    memorizeNew: newAnswer,
    memorizedPages: madaniLayout.pageWeight(imported),
  );

  /// ISO weekdays that are rest days.
  final Set<int> restWeekdays;

  final bool notificationsEnabled;
  final TimeOfDay notificationTime;

  /// Everything marked as memorized already.
  RangeSet get imported => RangeSet([for (final p in portions.keys) p.range]);

  OnboardingDraft copyWith({
    Map<ImportPortion, Strength>? portions,
    bool? memorizeNew,
    AmountUnit? unit,
    int? amount,
    int? startAt,
    PlanPreset? preset,
    bool? personalize,
    Set<int>? restWeekdays,
    bool? notificationsEnabled,
    TimeOfDay? notificationTime,
  }) => OnboardingDraft(
    portions: portions ?? this.portions,
    memorizeNew: memorizeNew ?? this.memorizeNew,
    unit: unit ?? this.unit,
    amount: amount ?? this.amount,
    startAt: startAt ?? this.startAt,
    preset: preset ?? this.preset,
    personalize: personalize ?? this.personalize,
    restWeekdays: restWeekdays ?? this.restWeekdays,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    notificationTime: notificationTime ?? this.notificationTime,
  );

  /// The plan setup creates: [preset] if given, else the chosen preset
  /// after "Personalize", else the recommended plan; with the answers
  /// applied: new memorization (if answered, and always off for the whole
  /// Quran) and weekday rest days.
  Plan buildPlan({
    required String id,
    required String name,
    required LocalDate today,
    PlanPreset? preset,
  }) {
    final chosen = preset ?? (personalize ? chosenPreset : null);
    final base =
        chosen?.build(id: id, name: name, createdAt: today) ??
        recommendation.build(id: id, name: name, createdAt: today);
    final newTrack = switch (newAnswer) {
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

  /// `Imported` events for [portions], dated [today], one per range with
  /// the strength of its portion (see [importRanges]).
  List<Event> importEvents(
    LocalDate today, {
    required String Function() newId,
    DateTime? now,
  }) {
    final at = (now ?? DateTime.now()).toUtc();
    return [
      for (final (i, (range, strength)) in importRanges(portions).indexed)
        Imported(
          id: newId(),
          date: today,
          createdAt: at.add(Duration(microseconds: i)),
          range: range,
          strength: strength,
        ),
    ];
  }

  /// A typical day of [preset] (default: the plan setup would create) with
  /// these answers: the busiest of the first [days] projected days (the
  /// earliest if several).
  DayPlan typicalDay(LocalDate today, {PlanPreset? preset, int days = 10}) {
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
