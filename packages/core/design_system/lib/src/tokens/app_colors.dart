import 'package:flutter/material.dart';

/// Semantic colour tokens. See `docs/design_system.md` §2.
///
/// Colour literals live only here and in `habit_color.dart`. The light and
/// dark sets are designed separately; neither is derived from the other.
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const new({
    required this.primary,
    required this.onPrimary,
    required this.primaryVivid,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.warningFill,
    required this.error,
    required this.onError,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSunken,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.border,
    required this.divider,
    required this.progressTrack,
    required this.progressFill,
    required this.bronze,
    required this.silver,
    required this.shadow,
    required this.highlight,
  });

  static const light = AppColors(
    primary: Color(0xFFC9471F),
    onPrimary: Color(0xFFFFFFFF),
    primaryVivid: Color(0xFFE0532B),
    primaryContainer: Color(0xFFFDE6DC),
    onPrimaryContainer: Color(0xFF6B2410),
    secondary: Color(0xFF3B3DA8),
    onSecondary: Color(0xFFFFFFFF),
    accent: Color(0xFFE9A21F),
    onAccent: Color(0xFF1B1C26),
    success: Color(0xFF17795A),
    warning: Color(0xFF93600F),
    warningFill: Color(0xFFF2B84B),
    error: Color(0xFFC93636),
    onError: Color(0xFFFFFFFF),
    background: Color(0xFFFAF8F5),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFF3F0EB),
    textPrimary: Color(0xFF1B1C26),
    textSecondary: Color(0xFF5E6070),
    textDisabled: Color(0xFF8E90A0),
    border: Color(0xFFE6E2DC),
    divider: Color(0xFFEFECE7),
    progressTrack: Color(0xFFEFEAE4),
    progressFill: Color(0xFFE0532B),
    bronze: Color(0xFFC98252),
    silver: Color(0xFF7A8499),
    shadow: Color(0xFF1B1C26),
    highlight: Color(0x00FFFFFF),
  );

  static const dark = AppColors(
    primary: Color(0xFFFF8A5C),
    onPrimary: Color(0xFF2A0E04),
    primaryVivid: Color(0xFFFF7A47),
    primaryContainer: Color(0xFF3A1E14),
    onPrimaryContainer: Color(0xFFFFD3C2),
    secondary: Color(0xFFA9ABFF),
    onSecondary: Color(0xFF14151C),
    accent: Color(0xFFF2B84B),
    onAccent: Color(0xFF1B1C26),
    success: Color(0xFF4FD1A0),
    warning: Color(0xFFF2B84B),
    warningFill: Color(0xFFF2B84B),
    error: Color(0xFFFF7A7A),
    onError: Color(0xFF2A0E04),
    background: Color(0xFF0F1016),
    surface: Color(0xFF171922),
    surfaceElevated: Color(0xFF1F2230),
    surfaceSunken: Color(0xFF12131A),
    textPrimary: Color(0xFFF2F1EE),
    textSecondary: Color(0xFFA6A8B6),
    textDisabled: Color(0xFF5A5D6E),
    border: Color(0xFF2A2D3B),
    divider: Color(0xFF232633),
    progressTrack: Color(0xFF262938),
    progressFill: Color(0xFFFF7A47),
    bronze: Color(0xFFD08A5B),
    silver: Color(0xFFA9B2C6),
    shadow: Color(0x00000000),
    highlight: Color(0x0FFFFFFF),
  );

  final Color primary;
  final Color onPrimary;

  /// Rings, progress and illustrations. Not for text: its contrast is too low.
  final Color primaryVivid;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color accent;
  final Color onAccent;
  final Color success;

  /// Warning text and icons.
  final Color warning;

  /// Warning backgrounds.
  final Color warningFill;
  final Color error;
  final Color onError;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSunken;
  final Color textPrimary;
  final Color textSecondary;

  /// Exempt from the contrast rules, so never use it for information.
  final Color textDisabled;
  final Color border;
  final Color divider;
  final Color progressTrack;
  final Color progressFill;

  /// Achievement tiers. Gold is [accent].
  final Color bronze;
  final Color silver;

  /// The tint of elevation shadows. Transparent in the dark theme, which
  /// shows elevation with lighter surfaces and a [highlight] border.
  final Color shadow;
  final Color highlight;

  /// Ember to saffron. Only for streak milestones and level badges.
  LinearGradient get milestoneGradient => LinearGradient(
    // Starts a little past ember, so that [onAccent] text stays readable.
    colors: [Color.lerp(primaryVivid, accent, 0.25)!, accent],
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryVivid,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? warning,
    Color? warningFill,
    Color? error,
    Color? onError,
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSunken,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? border,
    Color? divider,
    Color? progressTrack,
    Color? progressFill,
    Color? bronze,
    Color? silver,
    Color? shadow,
    Color? highlight,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryVivid: primaryVivid ?? this.primaryVivid,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      warningFill: warningFill ?? this.warningFill,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      progressTrack: progressTrack ?? this.progressTrack,
      progressFill: progressFill ?? this.progressFill,
      bronze: bronze ?? this.bronze,
      silver: silver ?? this.silver,
      shadow: shadow ?? this.shadow,
      highlight: highlight ?? this.highlight,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryVivid: Color.lerp(primaryVivid, other.primaryVivid, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      onPrimaryContainer: Color.lerp(
        onPrimaryContainer,
        other.onPrimaryContainer,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningFill: Color.lerp(warningFill, other.warningFill, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      progressFill: Color.lerp(progressFill, other.progressFill, t)!,
      bronze: Color.lerp(bronze, other.bronze, t)!,
      silver: Color.lerp(silver, other.silver, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
    );
  }
}
