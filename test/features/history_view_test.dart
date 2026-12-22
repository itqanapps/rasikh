import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/features/history/history_view.dart';
import 'package:rasikh/l10n/app_localizations_ar.dart';
import 'package:rasikh/l10n/app_localizations_en.dart';
import 'package:rasikh/shared/format/plan_text.dart';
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

  test('imports are labeled by strength', () {
    Imported imported(Strength strength) => Imported(
      id: 'i',
      date: date,
      createdAt: t,
      range: range,
      strength: strength,
    );
    bool near(String? _) => false;
    final ar = AppLocalizationsAr();
    final en = AppLocalizationsEn();
    expect(
      ar.eventLabel(imported(Strength.solid), isNearRule: near),
      'محفوظ سابقًا',
    );
    expect(
      ar.eventLabel(imported(Strength.weak), isNearRule: near),
      'محفوظ سابقًا، يحتاج مراجعة',
    );
    expect(
      en.eventLabel(imported(Strength.weak), isNearRule: near),
      'Memorized before, needs revision',
    );
  });
}
