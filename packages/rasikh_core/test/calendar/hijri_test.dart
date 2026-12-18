import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

void main() {
  test('converts Gregorian to Umm al-Qura', () {
    expect(
      HijriDate.fromLocalDate(LocalDate(2025, 3, 1)),
      const HijriDate(1446, 9, 1),
    );
    expect(
      HijriDate.fromLocalDate(LocalDate(2026, 2, 18)),
      const HijriDate(1447, 9, 1),
    );
    expect(
      HijriDate.fromLocalDate(LocalDate(2026, 3, 20)),
      const HijriDate(1447, 10, 1),
    );
  });

  test('applies the user offset', () {
    expect(
      HijriDate.fromLocalDate(LocalDate(2026, 2, 17), offset: 1),
      const HijriDate(1447, 9, 1),
    );
    expect(
      HijriDate.fromLocalDate(LocalDate(2026, 2, 19), offset: -1),
      const HijriDate(1447, 9, 1),
    );
  });

  test('converts back to Gregorian', () {
    expect(const HijriDate(1447, 9, 1).toLocalDate(), LocalDate(2026, 2, 18));
    expect(
      const HijriDate(1447, 9, 1).toLocalDate(offset: 1),
      LocalDate(2026, 2, 17),
    );
  });

  test('out of supported range', () {
    expect(HijriDate.tryFromLocalDate(LocalDate(2090, 1, 1)), isNull);
    expect(CalendarDay(LocalDate(2090, 1, 1)).hijri, isNull);
    expect(
      CalendarDay(LocalDate(2090, 1, 1)).dayOfMonth(CalendarSystem.hijri),
      isNull,
    );
  });
}
