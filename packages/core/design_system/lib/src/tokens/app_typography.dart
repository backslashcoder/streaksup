import 'package:flutter/material.dart';

/// The type scale. See `docs/design_system.md` §3.
///
/// The styles carry no colour, so text takes the colour of its surroundings.
abstract final class AppTypography {
  static const _jakarta = 'packages/design_system/PlusJakartaSans';
  static const _inter = 'packages/design_system/Inter';

  /// Digits of equal width, so that changing numbers do not shift.
  static const tabularFigures = [FontFeature.tabularFigures()];

  static const displayHero = TextStyle(
    fontFamily: _jakarta,
    fontSize: 56,
    height: 60 / 56,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.5,
    fontFeatures: tabularFigures,
  );

  static const display = TextStyle(
    fontFamily: _jakarta,
    fontSize: 40,
    height: 46 / 40,
    fontWeight: FontWeight.w800,
    letterSpacing: -1,
    fontFeatures: tabularFigures,
  );

  static const headlineLarge = TextStyle(
    fontFamily: _jakarta,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static const headlineSmall = TextStyle(
    fontFamily: _jakarta,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  static const titleLarge = TextStyle(
    fontFamily: _jakarta,
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  static const titleMedium = TextStyle(
    fontFamily: _jakarta,
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );

  static const titleSmall = TextStyle(
    fontFamily: _jakarta,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const bodyLarge = TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static const bodyMedium = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static const labelLarge = TextStyle(
    fontFamily: _inter,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static const labelMedium = TextStyle(
    fontFamily: _inter,
    fontSize: 13,
    height: 16 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static const caption = TextStyle(
    fontFamily: _inter,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );

  /// Pass upper-case text.
  static const overline = TextStyle(
    fontFamily: _inter,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1,
  );

  /// Fills Material's text theme, for the stock widgets we still use.
  static const materialTextTheme = TextTheme(
    displayLarge: displayHero,
    displayMedium: display,
    displaySmall: display,
    headlineLarge: headlineLarge,
    headlineMedium: headlineLarge,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: caption,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: caption,
  );
}
