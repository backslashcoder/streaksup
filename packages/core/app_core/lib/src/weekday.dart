/// A day of the week, numbered as in ISO 8601 (Monday is 1).
enum Weekday {
  monday(1),
  tuesday(2),
  wednesday(3),
  thursday(4),
  friday(5),
  saturday(6),
  sunday(7);

  new(this.isoNumber);

  /// Throws a [RangeError] unless [isoNumber] is between 1 and 7.
  factory fromIsoNumber(int isoNumber) {
    RangeError.checkValueInInterval(isoNumber, 1, 7, 'isoNumber');
    return values[isoNumber - 1];
  }

  final int isoNumber;
}
