import 'package:flutter/painting.dart';

/// The text styles. Inter is for reading, Manrope for headings and figures.
abstract final class AppTypography {
  static const body = TextStyle(
    fontFamily: 'packages/design_system/Inter',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
  static final TextStyle bodyRelaxed = body.copyWith(height: 24 / 14);
  static final TextStyle medium = body.copyWith(fontWeight: FontWeight.w500);
  static final TextStyle semibold = body.copyWith(fontWeight: FontWeight.w600);
  static final TextStyle bold = body.copyWith(fontWeight: FontWeight.w700);

  /// The labels of the charts.
  static final TextStyle tiny = body.copyWith(fontSize: 12, height: 1.5);

  /// Chips and uppercase labels.
  static final TextStyle caps = bold.copyWith(fontSize: 12, height: 16 / 12);

  /// Panel headings.
  static final TextStyle heading = display(19, tracking: -.035);

  /// Manrope at [size], with [tracking] in ems as in the reference.
  static TextStyle display(
    double size, {
    double height = 1.5,
    double tracking = 0,
  }) => TextStyle(
    fontFamily: 'packages/design_system/Manrope',
    fontSize: size,
    height: height,
    fontWeight: FontWeight.w800,
    letterSpacing: size * tracking,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
    // CSS drops the ligatures of text with letter spacing.
    fontFeatures: tracking == 0
        ? null
        : const [FontFeature.disable('liga'), FontFeature.disable('clig')],
  );

  /// Where a browser puts the baseline of a line: it rounds the metrics of
  /// the font first.
  static double browserBaseline(
    TextStyle style,
    double fontSize,
    double lineHeight,
  ) {
    final (ascent, descent) = style.fontFamily!.endsWith('Manrope')
        ? (1.066, .3)
        : (.96875, .2412);
    final up = (fontSize * ascent).round();
    final down = (fontSize * descent).round();
    return up + ((lineHeight - up - down) / 2).floorToDouble();
  }
}
