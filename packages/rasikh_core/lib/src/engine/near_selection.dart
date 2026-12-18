import '../calendar/local_date.dart';
import '../log/event.dart';
import '../plan/selector.dart';
import '../quran/mushaf_layout.dart';
import '../quran/range_set.dart';

/// Material a near [selector] picks for [date], from `Memorized` events
/// strictly before [date] (the result is not yet limited to what is still
/// memorized).
RangeSet nearSelection(
  Selector selector,
  List<Event> sorted,
  LocalDate date,
  MushafLayout layout,
) {
  final memorized = [
    for (final e in sorted)
      if (e is Memorized && e.date < date) e,
  ];
  RangeSet union(Iterable<Memorized> events) =>
      RangeSet([for (final e in events) e.range]);

  switch (selector) {
    case MemDaysSelector(:final n):
      final days = <LocalDate>{for (final e in memorized) e.date}.toList();
      if (days.isEmpty) return RangeSet.empty;
      final first = days[days.length - n < 0 ? 0 : days.length - n];
      return union(memorized.where((e) => e.date >= first));
    case CalDaysSelector(:final n):
      final from = date.addDays(-n);
      return union(memorized.where((e) => e.date >= from));
    case LastPagesSelector(:final n):
      final picked = <Memorized>[];
      var pages = 0.0;
      for (final e in memorized.reversed) {
        if (pages >= n - 1e-9) break;
        picked.add(e);
        pages += layout.rangePageWeight(e.range);
      }
      return union(picked);
    case EstablishedSelector() ||
        AllMemorizedSelector() ||
        FixedRangeSelector():
      throw ArgumentError('Not a near selector: $selector');
  }
}
