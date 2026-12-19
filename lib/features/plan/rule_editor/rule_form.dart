import 'package:rasikh_core/rasikh_core.dart';

/// The material choices of the rule editor (mvp.md §4).
enum SelectorKind {
  memDays,
  calDays,
  lastPages,
  established,
  allMemorized,
  fixedRange;

  bool get isNear => index <= lastPages.index;

  /// Near selectors take a count.
  bool get hasCount => isNear;
}

enum CadenceKind { daily, weekdays, monthDays }

enum SizingKind { cycle, amount }

/// The editable fields of a rule; every choice keeps its value while
/// another is selected, so switching back restores it.
class RuleForm {
  RuleForm({
    this.selector = SelectorKind.established,
    this.count = 3,
    List<AyahRange>? ranges,
    this.cadence = CadenceKind.daily,
    Set<int>? weekdays,
    Set<int>? monthDays,
    this.monthCalendar = CalendarSystem.hijri,
    this.sizing = SizingKind.cycle,
    this.cycleDays = 30,
    this.pages = 20,
  }) : ranges = ranges ?? [],
       weekdays = weekdays ?? {DateTime.friday},
       monthDays = monthDays ?? {1, 15};

  /// The form for an existing [rule].
  factory RuleForm.of(Rule rule) {
    final form = RuleForm();
    switch (rule.selector) {
      case MemDaysSelector(:final n):
        form
          ..selector = SelectorKind.memDays
          ..count = n;
      case CalDaysSelector(:final n):
        form
          ..selector = SelectorKind.calDays
          ..count = n;
      case LastPagesSelector(:final n):
        form
          ..selector = SelectorKind.lastPages
          ..count = n;
      case EstablishedSelector():
        form.selector = SelectorKind.established;
      case AllMemorizedSelector():
        form.selector = SelectorKind.allMemorized;
      case FixedRangeSelector(:final ranges):
        form
          ..selector = SelectorKind.fixedRange
          ..ranges = [...ranges.ranges];
    }
    switch (rule.cadence) {
      case DailyCadence():
        form.cadence = CadenceKind.daily;
      case WeekdaysCadence(:final weekdays):
        form
          ..cadence = CadenceKind.weekdays
          ..weekdays = {...weekdays};
      case MonthDaysCadence(:final days, :final calendar):
        form
          ..cadence = CadenceKind.monthDays
          ..monthDays = {...days}
          ..monthCalendar = calendar;
    }
    switch (rule.sizing) {
      case FixedCycle(:final days):
        form
          ..sizing = SizingKind.cycle
          ..cycleDays = days;
      case FixedAmount(:final pages):
        form
          ..sizing = SizingKind.amount
          ..pages = pages.round().clamp(1, 604);
      case null:
        break;
    }
    return form;
  }

  SelectorKind selector;
  int count;
  List<AyahRange> ranges;
  CadenceKind cadence;
  Set<int> weekdays;
  Set<int> monthDays;
  CalendarSystem monthCalendar;
  SizingKind sizing;
  int cycleDays;
  int pages;

  /// Whether the choices make a valid rule.
  bool get isValid =>
      (selector != SelectorKind.fixedRange || ranges.isNotEmpty) &&
      (cadence != CadenceKind.weekdays || weekdays.isNotEmpty) &&
      (cadence != CadenceKind.monthDays || monthDays.isNotEmpty);

  Selector buildSelector() => switch (selector) {
    SelectorKind.memDays => MemDaysSelector(count),
    SelectorKind.calDays => CalDaysSelector(count),
    SelectorKind.lastPages => LastPagesSelector(count),
    SelectorKind.established => const EstablishedSelector(),
    SelectorKind.allMemorized => const AllMemorizedSelector(),
    SelectorKind.fixedRange => FixedRangeSelector(RangeSet(ranges)),
  };

  Cadence buildCadence() => switch (cadence) {
    CadenceKind.daily => const DailyCadence(),
    CadenceKind.weekdays => WeekdaysCadence({...weekdays}),
    CadenceKind.monthDays => MonthDaysCadence({
      ...monthDays,
    }, calendar: monthCalendar),
  };

  Sizing? buildSizing() => selector.isNear
      ? null
      : sizing == SizingKind.cycle
      ? FixedCycle(cycleDays)
      : FixedAmount(pages);

  /// The rule. An edit keeps the [original]'s id and start date (so a
  /// rotation keeps its progress) unless its kind changes; a new rule, or
  /// one that changes kind, starts [today] with a [newId].
  Rule build({
    Rule? original,
    required LocalDate today,
    required String Function() newId,
  }) {
    final selector = buildSelector();
    final keep =
        original != null && original.selector.isNear == selector.isNear;
    return Rule(
      id: keep ? original.id : newId(),
      label: keep ? original.label : null,
      selector: selector,
      cadence: buildCadence(),
      sizing: buildSizing(),
      createdAt: keep ? original.createdAt : today,
    );
  }
}
