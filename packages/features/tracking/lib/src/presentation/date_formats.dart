import 'package:app_core/app_core.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Dates and times in the user's language.
extension DateFormats on BuildContext {
  String get _locale => Localizations.localeOf(this).toLanguageTag();

  /// `Wednesday, December 23`
  String longDate(LocalDate date) =>
      DateFormat.MMMMEEEEd(_locale).format(_dateTime(date));

  /// `Wednesday, December 23, 2026`
  String fullDate(LocalDate date) =>
      DateFormat.yMMMMEEEEd(_locale).format(_dateTime(date));

  /// `Wednesday, Dec 23`
  String dayHeading(LocalDate date) =>
      DateFormat('EEEE, MMM d', _locale).format(_dateTime(date));

  /// `Dec 23`
  String shortDate(LocalDate date) =>
      DateFormat.MMMd(_locale).format(_dateTime(date));

  /// `Wed`
  String weekdayName(LocalDate date) =>
      DateFormat.E(_locale).format(_dateTime(date));

  /// `December 2026`
  String monthName(LocalDate date) =>
      DateFormat.yMMMM(_locale).format(_dateTime(date));

  /// `7:00 AM`
  String timeOfDay(LocalTimeOfDay time) =>
      DateFormat.jm(_locale)
          .format(DateTime(2000, 1, 1, time.hour, time.minute))
          // Browsers draw this narrow space at full width.
          .replaceAll('\u202F', ' ');

  static DateTime _dateTime(LocalDate date) =>
      DateTime(date.year, date.month, date.day);
}
