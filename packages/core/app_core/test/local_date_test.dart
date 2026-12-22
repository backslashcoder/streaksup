import 'package:app_core/app_core.dart';
import 'package:test/test.dart';

void main() {
  group('LocalDate', () {
    test('rejects dates that do not exist', () {
      expect(() => LocalDate(2026, 2, 29), throwsArgumentError);
      expect(() => LocalDate(2026, 13, 1), throwsArgumentError);
      expect(() => LocalDate(2026, 4, 31), throwsArgumentError);
      expect(() => LocalDate(2026, 1, 0), throwsArgumentError);
    });

    test('accepts 29 February only in leap years', () {
      expect(LocalDate(2028, 2, 29).toIso(), '2028-02-29');
      expect(LocalDate(2000, 2, 29).toIso(), '2000-02-29');
      expect(() => LocalDate(2100, 2, 29), throwsArgumentError);
    });

    test('drops the time and keeps the date the value shows', () {
      expect(
        LocalDate.fromDateTime(DateTime(2026, 12, 21, 23, 59, 59)),
        LocalDate(2026, 12, 21),
      );
      expect(
        LocalDate.fromDateTime(DateTime.utc(2026, 12, 21, 23, 59)),
        LocalDate(2026, 12, 21),
      );
    });

    test('adds days across month, year and leap day boundaries', () {
      expect(LocalDate(2026, 12, 31).addDays(1), LocalDate(2027, 1, 1));
      expect(LocalDate(2027, 1, 1).addDays(-1), LocalDate(2026, 12, 31));
      expect(LocalDate(2028, 2, 28).addDays(1), LocalDate(2028, 2, 29));
      expect(LocalDate(2026, 2, 28).addDays(1), LocalDate(2026, 3, 1));
    });

    test('steps one day at a time through ten years without a gap', () {
      // Covers every daylight saving change, whatever zone the test runs in.
      final start = LocalDate(2020, 1, 1);
      var date = start;
      for (var i = 0; i < 3653; i++) {
        final next = date.addDays(1);
        expect(date.daysUntil(next), 1);
        expect(next.weekday.isoNumber, date.weekday.isoNumber % 7 + 1);
        date = next;
      }
      expect(date, LocalDate(2030, 1, 1));
      expect(start.daysUntil(date), 3653);
    });

    test('counts days in both directions', () {
      final a = LocalDate(2026, 3, 28);
      final b = LocalDate(2026, 3, 30);
      expect(a.daysUntil(b), 2);
      expect(b.daysUntil(a), -2);
      expect(a.daysUntil(a), 0);
    });

    test('knows the weekday', () {
      expect(LocalDate(2026, 6, 1).weekday, Weekday.monday);
      expect(LocalDate(2026, 6, 7).weekday, Weekday.sunday);
    });

    test('compares and sorts by date', () {
      final early = LocalDate(2026, 1, 31);
      final late = LocalDate(2026, 2, 1);
      expect(early < late, isTrue);
      expect(early <= LocalDate(2026, 1, 31), isTrue);
      expect(late > early, isTrue);
      expect(late >= early, isTrue);
      expect([late, early]..sort(), [early, late]);
    });

    test('has value equality, so it works in sets', () {
      expect({LocalDate(2026, 1, 1), LocalDate(2026, 1, 1)}, hasLength(1));
    });

    test('round-trips through ISO text', () {
      expect(LocalDate(2026, 3, 5).toIso(), '2026-03-05');
      expect(LocalDate.parseIso('2026-03-05'), LocalDate(2026, 3, 5));
    });

    test('rejects text that is not a yyyy-MM-dd date', () {
      for (final input in [
        '',
        '2026-3-5',
        '05-03-2026',
        '2026-02-30',
        '2026-03-05T10:00:00',
      ]) {
        expect(
          () => LocalDate.parseIso(input),
          throwsFormatException,
          reason: input,
        );
      }
    });
  });
}
