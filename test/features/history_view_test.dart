import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/features/history/history_view.dart';
import 'package:rasikh_core/rasikh_core.dart';

void main() {
  final date = LocalDate(2026, 12, 18);
  final t = DateTime.utc(2026, 12, 18);
  final range = Quran.surah(114).range;

  test('free revisions from the map are listed under other', () {
    final task = Revised(id: 't', date: date, createdAt: t, range: range);
    final map = Revised(
      id: 'm',
      date: date,
      createdAt: t,
      range: range,
      source: RevisionSource.map,
    );
    expect(matchesFilter(task, HistoryFilter.near, null), isTrue);
    expect(matchesFilter(map, HistoryFilter.near, null), isFalse);
    expect(matchesFilter(map, HistoryFilter.far, null), isFalse);
    expect(matchesFilter(map, HistoryFilter.other, null), isTrue);
    expect(matchesFilter(map, HistoryFilter.all, null), isTrue);
  });
}
