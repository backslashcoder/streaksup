import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Builds the light and dark [ThemeData] from the design tokens.
abstract final class AppTheme {
  static ThemeData light() => _build(AppColors.light, Brightness.light);
  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    // Filled in from the tokens so that the date and time pickers match.
    final scheme = ColorScheme(
      brightness: brightness,
      primary: AppPalette.brand,
      onPrimary: AppPalette.onBrand,
      primaryContainer: colors.soft,
      onPrimaryContainer: colors.accent,
      secondary: colors.accent,
      onSecondary: colors.panel,
      secondaryContainer: colors.soft,
      onSecondaryContainer: colors.accent,
      tertiaryContainer: colors.soft,
      onTertiaryContainer: colors.accent,
      error: AppPalette.danger,
      onError: AppPalette.onBrand,
      surface: colors.panel,
      onSurface: colors.ink,
      onSurfaceVariant: colors.muted,
      surfaceContainerHigh: colors.panel,
      surfaceContainerHighest: colors.soft,
      outline: colors.line,
      outlineVariant: colors.line,
      surfaceTint: Colors.transparent,
    );
    final icons = brightness == Brightness.light
        ? SystemUiOverlayStyle.dark
        : SystemUiOverlayStyle.light;
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.paper,
      // The same sizes with a mouse as with a finger.
      visualDensity: VisualDensity.standard,
      splashFactory: NoSplash.splashFactory,
      fontFamily: AppTypography.body.fontFamily,
      appBarTheme: AppBarTheme(
        systemOverlayStyle: icons.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.accent,
          textStyle: AppTypography.semibold,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.ink,
        selectionColor: AppPalette.meter.withValues(alpha: .35),
        selectionHandleColor: colors.accent,
      ),
      extensions: [colors],
    );
  }
}
