import 'package:app_core/src/local_date.dart';

/// The source of the current time. Inject it instead of calling
/// [DateTime.now], so that tests control the time.
abstract interface class Clock {
  /// The current moment in the device's time zone.
  DateTime now();

  /// The current date in the device's time zone.
  LocalDate today();
}

final class SystemClock implements Clock {
  const new();

  @override
  DateTime now() => DateTime.now();

  @override
  LocalDate today() => LocalDate.fromDateTime(now());
}

/// A clock for tests that always shows the same time.
final class FixedClock implements Clock {
  const new(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;

  @override
  LocalDate today() => LocalDate.fromDateTime(_now);
}
