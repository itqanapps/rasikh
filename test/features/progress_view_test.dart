import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/features/progress/progress_view.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../helpers/app.dart';

void main() {
  final plan = PlanPreset.starter.build(
    id: 'p',
    name: 'p',
    createdAt: LocalDate(2026, 12, 1),
  );

  test('nothing memorized is exactly zero', () {
    final view = ProgressView(today: testToday, plan: plan, events: const []);
    expect(view.memorizedAyahs, 0);
    expect(view.memorizedPages, 0);
    expect(view.memorizedShare, 0);
    expect(view.juzEquivalent, 0);
    expect(roundPagesForDisplay(view.memorizedPages), 0);
  });

  test('the whole mushaf is 604 pages and 30 juz', () {
    final view = ProgressView(
      today: testToday,
      plan: plan,
      events: [
        Imported(
          id: 'i',
          date: LocalDate(2026, 12, 1),
          createdAt: DateTime.utc(2026, 12, 1),
          range: AyahRange(1, Quran.ayahCount),
          strength: Strength.solid,
        ),
      ],
    );
    expect(view.memorizedAyahs, Quran.ayahCount);
    expect(view.memorizedPages, closeTo(604, 1e-6));
    expect(roundPagesForDisplay(view.memorizedPages), 604);
    expect(view.memorizedShare, closeTo(1, 1e-9));
    expect(view.juzEquivalent, closeTo(30, 1e-6));
  });
}
