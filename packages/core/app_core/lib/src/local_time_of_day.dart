import 'package:meta/meta.dart';

/// A wall-clock time with no date and no time zone, such as a reminder time.
@immutable
final class LocalTimeOfDay implements Comparable<LocalTimeOfDay> {
  /// Throws a [RangeError] if [hour] or [minute] is out of range.
  factory(int hour, int minute) {
    RangeError.checkValueInInterval(hour, 0, 23, 'hour');
    RangeError.checkValueInInterval(minute, 0, 59, 'minute');
    return LocalTimeOfDay._(hour, minute);
  }

  const new _(this.hour, this.minute);

  /// Parses `HH:mm` or `HH:mm:ss`, the format of a Postgres `time`. Seconds
  /// are dropped.
  ///
  /// Throws a [FormatException] for anything else.
  factory parseIso(String input) {
    final match = _isoPattern.firstMatch(input);
    if (match == null) {
      throw FormatException('Expected HH:mm or HH:mm:ss', input);
    }
    return LocalTimeOfDay._(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
    );
  }

  static final _isoPattern = RegExp(
    r'^([01]\d|2[0-3]):([0-5]\d)(?::[0-5]\d(?:\.\d+)?)?$',
  );

  final int hour;
  final int minute;

  /// Formats as `HH:mm`.
  String toIso() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(LocalTimeOfDay other) =>
      (hour * 60 + minute).compareTo(other.hour * 60 + other.minute);

  @override
  bool operator ==(Object other) =>
      other is LocalTimeOfDay && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => toIso();
}
