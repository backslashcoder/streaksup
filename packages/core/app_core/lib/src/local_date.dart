import 'package:app_core/src/weekday.dart';
import 'package:meta/meta.dart';

/// A calendar date with no time and no time zone.
///
/// Arithmetic runs in UTC, where every day is 24 hours long, so a daylight
/// saving change can never skip or repeat a day.
@immutable
final class LocalDate implements Comparable<LocalDate> {
  /// Throws an [ArgumentError] if the date does not exist, such as 30 February.
  factory(int year, int month, int day) {
    final utc = DateTime.utc(year, month, day);
    if (utc.year != year || utc.month != month || utc.day != day) {
      throw ArgumentError('Not a calendar date: $year-$month-$day');
    }
    return LocalDate._(utc);
  }

  const new _(this._utc);

  /// The date [dateTime] shows in its own time zone. The time is dropped.
  new fromDateTime(DateTime dateTime)
    : this._(DateTime.utc(dateTime.year, dateTime.month, dateTime.day));

  /// Parses `yyyy-MM-dd`, the format of a Postgres `date`.
  ///
  /// Throws a [FormatException] for any other format or a date that does not
  /// exist.
  factory parseIso(String input) {
    final match = _isoPattern.firstMatch(input);
    if (match == null) {
      throw FormatException('Expected yyyy-MM-dd', input);
    }
    try {
      return LocalDate(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      );
      // The constructor reports a date that does not exist this way.
      // ignore: avoid_catching_errors
    } on ArgumentError {
      throw FormatException('Not a calendar date', input);
    }
  }

  static final _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  Weekday get weekday => Weekday.fromIsoNumber(_utc.weekday);

  /// The date [days] after this one, or before it if [days] is negative.
  LocalDate addDays(int days) => LocalDate._(_utc.add(Duration(days: days)));

  /// The number of days from this date to [other]. Negative if [other] is
  /// earlier.
  int daysUntil(LocalDate other) => other._utc.difference(_utc).inDays;

  bool operator <(LocalDate other) => compareTo(other) < 0;
  bool operator <=(LocalDate other) => compareTo(other) <= 0;
  bool operator >(LocalDate other) => compareTo(other) > 0;
  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  @override
  int compareTo(LocalDate other) => _utc.compareTo(other._utc);

  /// Formats as `yyyy-MM-dd`.
  String toIso() => _utc.toIso8601String().substring(0, 10);

  @override
  bool operator ==(Object other) => other is LocalDate && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => toIso();
}
