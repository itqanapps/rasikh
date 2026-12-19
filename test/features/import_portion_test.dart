import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/features/onboarding/import_portion.dart';
import 'package:rasikh/features/onboarding/onboarding_controller.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../data/test_db.dart';

void main() {
  test('juz and surah lookups', () {
    expect(juzFirstSurah(1), 1);
    expect(juzFirstSurah(2), 2);
    expect(juzFirstSurah(30), 78);
    expect(surahJuz(67), 29);
    expect(surahJuz(114), 30);
  });

  test('each portion keeps its strength; overlaps need revision', () {
    final juz30 = madaniLayout.unitRange(QuranDivision.juz, 30);
    final naba = Quran.surah(78).range;
    final ranges = importRanges({
      const ImportPortion.juz(30): Strength.solid,
      const ImportPortion.surah(78): Strength.weak,
      const ImportPortion.surah(67): Strength.solid,
    });
    expect(ranges, [
      (Quran.surah(67).range, Strength.solid),
      (naba, Strength.weak),
      (AyahRange(naba.end + 1, juz30.end), Strength.solid),
    ]);
  });

  test('a juz group of surahs is selected and cleared at once', () {
    final container = testContainer();
    final controller = container.read(onboardingProvider.notifier);
    container.listen(onboardingProvider, (_, _) {});

    controller.toggleSurah(78);
    controller.setStrength(const ImportPortion.surah(78), Strength.weak);
    controller.toggleSurahs([78, 79, 80]);
    var draft = container.read(onboardingProvider);
    expect(draft.surahs, {78, 79, 80});
    // A portion picked before keeps its strength.
    expect(draft.portions[const ImportPortion.surah(78)], Strength.weak);
    expect(draft.commonStrength, isNull);

    controller.setAllStrengths(Strength.solid);
    expect(container.read(onboardingProvider).commonStrength, Strength.solid);

    controller.toggleSurahs([78, 79, 80]);
    draft = container.read(onboardingProvider);
    expect(draft.portions, isEmpty);
  });
}
