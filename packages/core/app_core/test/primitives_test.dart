import 'package:app_core/app_core.dart';
import 'package:test/test.dart';

void main() {
  group('Weekday', () {
    test('maps ISO numbers both ways', () {
      for (final day in Weekday.values) {
        expect(Weekday.fromIsoNumber(day.isoNumber), day);
      }
    });

    test('rejects numbers outside 1 to 7', () {
      expect(() => Weekday.fromIsoNumber(0), throwsRangeError);
      expect(() => Weekday.fromIsoNumber(8), throwsRangeError);
    });
  });

  group('LocalTimeOfDay', () {
    test('rejects times outside the day', () {
      expect(() => LocalTimeOfDay(24, 0), throwsRangeError);
      expect(() => LocalTimeOfDay(-1, 0), throwsRangeError);
      expect(() => LocalTimeOfDay(0, 60), throwsRangeError);
    });

    test('reads a Postgres time and writes HH:mm', () {
      expect(LocalTimeOfDay.parseIso('07:05:00'), LocalTimeOfDay(7, 5));
      expect(LocalTimeOfDay.parseIso('23:59'), LocalTimeOfDay(23, 59));
      expect(LocalTimeOfDay(7, 5).toIso(), '07:05');
    });

    test('rejects malformed text', () {
      for (final input in ['', '7:05', '24:00', '12:60', 'noon']) {
        expect(
          () => LocalTimeOfDay.parseIso(input),
          throwsFormatException,
          reason: input,
        );
      }
    });

    test('sorts by time', () {
      final times = [LocalTimeOfDay(9, 0), LocalTimeOfDay(8, 59)]..sort();
      expect(times.first, LocalTimeOfDay(8, 59));
    });
  });

  group('FixedClock', () {
    test('always shows the same date and time', () {
      final clock = FixedClock(DateTime(2026, 12, 31, 23, 59));
      expect(clock.now(), DateTime(2026, 12, 31, 23, 59));
      expect(clock.today(), LocalDate(2026, 12, 31));
    });
  });

  group('Result', () {
    String describe(Result<int> result) => switch (result) {
      Success(:final value) => 'value $value',
      Err(:final failure) => 'failed: ${failure.message}',
    };

    test('switches over both cases', () {
      expect(describe(const Success(3)), 'value 3');
      expect(describe(const Err(NetworkFailure('offline'))), 'failed: offline');
    });
  });
}
