import 'package:rasikh_core/rasikh_core.dart';
import 'package:rasikh_core/src/engine/snapping.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  const layout = madaniLayout;
  CycleOrder ayahsOf(List<AyahRange> ranges) => CycleOrder(ranges, layout);
  final juz30 = ayahsOf([juz(30)]);

  /// End index for a task of [amount] pages from the start of [order],
  /// with a window of half the amount.
  int chooseEnd(CycleOrder order, double amount, Boundary boundary) => snapEnd(
    order,
    start: 0,
    target: amount,
    window: amount / 2,
    boundary: boundary,
  );

  AyahRef endFor(CycleOrder order, double amount, Boundary boundary) =>
      AyahRef.fromIndex(order.ayahs[chooseEnd(order, amount, boundary)]);

  test('ayah boundary keeps the exact amount', () {
    // Pages 582-583 end at 79:15; 1.5 pages ends mid page 583.
    expect(endFor(juz30, 2, Boundary.ayah), AyahRef(79, 15));
    final end = chooseEnd(juz30, 1.5, Boundary.ayah);
    expect(
      layout.rangePageWeight(AyahRange(juz30.ayahs.first, juz30.ayahs[end])),
      greaterThanOrEqualTo(1.5),
    );
    expect(layout.pageOf(juz30.ayahs[end]), 583);
  });

  test('page boundary picks the closest page end', () {
    expect(endFor(juz30, 2.4, Boundary.page), AyahRef(79, 15));
    expect(endFor(juz30, 2.6, Boundary.page), AyahRef(79, 46));
  });

  test('ties go to the later boundary', () {
    // 1.5 pages: the ends of pages 582 and 583 are both 0.5 away.
    expect(endFor(juz30, 1.5, Boundary.page), AyahRef(79, 15));
  });

  test('surah boundary snaps to the closest surah end in the window', () {
    // Surah 78 ends at 1.4 pages, surah 79 at 3 pages.
    expect(endFor(juz30, 1, Boundary.surah), AyahRef(78, 40));
    expect(endFor(juz30, 2, Boundary.surah), AyahRef(78, 40));
    expect(endFor(juz30, 2.5, Boundary.surah), AyahRef(79, 46));
  });

  test("rub' and hizb boundaries", () {
    // Rub' 233 is 78:1-79:46 (3 pages).
    expect(endFor(juz30, 2, Boundary.rub), AyahRef(79, 46));
    // No hizb end within 1-3 pages: falls back to the closest page end.
    expect(endFor(juz30, 2, Boundary.hizb), AyahRef(79, 15));
  });

  test('long surah falls back to the nearest page end', () {
    final baqarah = ayahsOf([surah(2)]);
    // Pages 2-6 are 2:1-2:37.
    expect(endFor(baqarah, 5, Boundary.surah), AyahRef(2, 37));
    final fromMiddle = ayahsOf([span(2, 30, 2, 286)]);
    // 2:30 starts page 6, so five pages end with page 10.
    expect(
      layout.pageOf(fromMiddle.ayahs[chooseEnd(fromMiddle, 5, Boundary.surah)]),
      10,
    );
    expect(
      layout.isUnitEnd(
        QuranDivision.page,
        fromMiddle.ayahs[chooseEnd(fromMiddle, 5, Boundary.surah)],
      ),
      isTrue,
    );
  });

  test('no page end in a small window keeps the raw end', () {
    final fromMiddle = ayahsOf([span(2, 8, 2, 286)]);
    final end = chooseEnd(fromMiddle, 0.3, Boundary.surah);
    expect(end, chooseEnd(fromMiddle, 0.3, Boundary.ayah));
  });

  test('gaps in the material count as boundaries', () {
    // Only part of al-Baqarah followed by juz 30: 2:50 ends the memorized
    // part of the surah.
    final material = ayahsOf([span(2, 1, 2, 50), juz(30)]);
    final weight = layout.rangePageWeight(span(2, 1, 2, 50));
    expect(endFor(material, weight + 0.3, Boundary.surah), AyahRef(2, 50));
  });

  test('never extends beyond the material', () {
    final small = ayahsOf([surah(112), surah(113)]);
    expect(endFor(small, 5, Boundary.surah), AyahRef(113, 5));
  });
}
