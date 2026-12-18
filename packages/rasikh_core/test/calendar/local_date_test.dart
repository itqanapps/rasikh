import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

void main() {
  group('LocalDate', () {
    test('validates', () {
      expect(() => LocalDate(2026, 2, 29), throwsArgumentError);
      expect(LocalDate(2028, 2, 29).day, 29);
      expect(() => LocalDate(2026, 13, 1), throwsArgumentError);
    });

    test('parses and prints ISO', () {
      expect(LocalDate.parse('2026-12-19'), LocalDate(2026, 12, 19));
      expect(LocalDate(2026, 1, 5).toIso(), '2026-01-05');
      expect(() => LocalDate.parse('2026-2-1'), throwsFormatException);
      expect(() => LocalDate.parse('2026-02-30'), throwsFormatException);
    });

    test('arithmetic across months, years and DST dates', () {
      final d = LocalDate(2026, 12, 30);
      expect(d.addDays(3), LocalDate(2027, 1, 2));
      expect(d.addDays(-30), LocalDate(2026, 11, 30));
      expect(LocalDate(2027, 1, 2).difference(d), 3);
      expect(LocalDate(2026, 3, 29).addDays(1), LocalDate(2026, 3, 30));
      expect(LocalDate(2028, 2, 28).addDays(1), LocalDate(2028, 2, 29));
      expect(LocalDate.fromEpochDay(0), LocalDate(1970, 1, 1));
      expect(LocalDate(1970, 1, 11).epochDay, 10);
    });

    test('ISO weekday', () {
      expect(LocalDate(2026, 12, 18).weekday, DateTime.friday);
      expect(LocalDate(2026, 12, 20).weekday, DateTime.sunday);
      expect(LocalDate(2026, 12, 21).weekday, 1);
    });

    test('ordering and equality', () {
      final a = LocalDate(2026, 1, 1);
      final b = LocalDate(2026, 1, 2);
      expect(a < b, isTrue);
      expect(b >= a, isTrue);
      expect(a <= a, isTrue);
      expect(a.compareTo(b), lessThan(0));
      expect(LocalDate(2026, 1, 1), a);
      expect({a, LocalDate(2026, 1, 1)}, hasLength(1));
    });
  });
}
