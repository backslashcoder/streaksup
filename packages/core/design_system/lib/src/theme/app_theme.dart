import 'package:design_system/src/theme/filled_input_border.dart';
import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Builds the light and dark [ThemeData] from the design tokens.
abstract final class AppTheme {
  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    // Filled in from the tokens so that stock Material widgets match.
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.primaryContainer,
      onPrimaryContainer: colors.onPrimaryContainer,
      secondary: colors.secondary,
      onSecondary: colors.onSecondary,
      secondaryContainer: colors.primaryContainer,
      onSecondaryContainer: colors.onPrimaryContainer,
      tertiary: colors.accent,
      onTertiary: colors.onAccent,
      error: colors.error,
      onError: colors.onError,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.surfaceElevated,
      surfaceContainerHighest: colors.surfaceSunken,
      outline: colors.border,
      outlineVariant: colors.divider,
      surfaceTint: Colors.transparent,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      dividerColor: colors.divider,
      // Pressed elements shrink slightly instead of rippling.
      splashFactory: NoSplash.splashFactory,
      textTheme: AppTypography.materialTextTheme.apply(
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        scrolledUnderElevation: 0,
        systemOverlayStyle: _overlayStyle(brightness),
      ),
      inputDecorationTheme: _inputs(colors),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceElevated,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheet),
        showDragHandle: true,
        dragHandleColor: colors.textDisabled,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: const WidgetStatePropertyAll(AppTypography.labelMedium),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadii.md),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
          side: WidgetStatePropertyAll(BorderSide(color: colors.border)),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.primary,
        selectionColor: colors.primary.withValues(alpha: 0.24),
        selectionHandleColor: colors.primary,
      ),
      extensions: [colors],
    );
  }

  static InputDecorationThemeData _inputs(AppColors colors) {
    FilledInputBorder border(Color color, [double width = 1]) =>
        FilledInputBorder(
          borderRadius: AppRadii.md,
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationThemeData(
      filled: true,
      fillColor: colors.surface,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: AppTypography.bodyLarge.copyWith(color: colors.textSecondary),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
        final color = states.contains(WidgetState.error)
            ? colors.error
            : states.contains(WidgetState.focused)
            ? colors.primary
            : colors.textSecondary;
        return AppTypography.labelMedium.copyWith(color: color);
      }),
      hintStyle: AppTypography.bodyLarge.copyWith(color: colors.textSecondary),
      errorStyle: AppTypography.caption.copyWith(color: colors.error),
      errorMaxLines: 3,
      prefixIconColor: colors.textSecondary,
      suffixIconColor: colors.textSecondary,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      enabledBorder: border(colors.border),
      disabledBorder: border(colors.divider),
      focusedBorder: border(colors.primary, 1.5),
      errorBorder: border(colors.error),
      focusedErrorBorder: border(colors.error, 1.5),
    );
  }

  /// Transparent system bars with icons that suit [brightness].
  static SystemUiOverlayStyle _overlayStyle(Brightness brightness) {
    final style = brightness == Brightness.light
        ? SystemUiOverlayStyle.dark
        : SystemUiOverlayStyle.light;
    return style.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    );
  }
}
