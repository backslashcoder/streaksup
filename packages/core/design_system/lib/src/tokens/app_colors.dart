import 'package:flutter/material.dart';

/// The colours that change with the theme. The names are those of the design
/// reference. See `docs/design_system.md`.
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const new({
    required this.paper,
    required this.panel,
    required this.ink,
    required this.muted,
    required this.line,
    required this.soft,
    required this.accent,
  });

  static const light = AppColors(
    paper: Color(0xFFF8F7FB),
    panel: Color(0xFFFFFFFF),
    ink: Color(0xFF221B34),
    muted: Color(0xFF665E76),
    line: Color(0xFFEBE8F0),
    soft: Color(0xFFF0EBFB),
    accent: Color(0xFF623BBB),
  );

  static const dark = AppColors(
    paper: Color(0xFF171320),
    panel: Color(0xFF221C2E),
    ink: Color(0xFFF5EFFF),
    muted: Color(0xFFC0B4D0),
    line: Color(0xFF3B314B),
    soft: Color(0xFF342647),
    accent: Color(0xFFCCB4FF),
  );

  /// The page behind the panels.
  final Color paper;

  /// Cards, the sidebar, the header and form controls.
  final Color panel;

  final Color ink;
  final Color muted;
  final Color line;

  /// Selected and hovered items, and empty tracks.
  final Color soft;

  final Color accent;

  @override
  AppColors copyWith({
    Color? paper,
    Color? panel,
    Color? ink,
    Color? muted,
    Color? line,
    Color? soft,
    Color? accent,
  }) => AppColors(
    paper: paper ?? this.paper,
    panel: panel ?? this.panel,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    line: line ?? this.line,
    soft: soft ?? this.soft,
    accent: accent ?? this.accent,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      paper: Color.lerp(paper, other.paper, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      soft: Color.lerp(soft, other.soft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
    );
  }
}

/// The colours that are the same in both themes.
abstract final class AppPalette {
  static const brand = Color(0xFF6037B6);
  static const brandHover = Color(0xFF512A9C);
  static const brandShadow = Color(0x346037B6);
  static const flame = Color(0xFFFFD1BC);
  static const onBrand = Color(0xFFFFFFFF);

  static const danger = Color(0xFFB64F3C);
  static const notification = Color(0xFFE47B67);
  static const dateDot = Color(0xFFD67965);

  static const avatar = Color(0xFFEEE4FC);
  static const avatarBorder = Color(0xFFE6D8FA);
  static const onAvatar = Color(0xFF5E3899);

  static const check = Color(0xFF7046C7);
  static const checkBorder = Color(0xFF9A8CAA);
  static const checkbox = Color(0xFF6539B2);

  static const meter = Color(0xFF9065E6);
  static const bar = Color(0xFFC8B0F4);
  static const barHover = Color(0xFFA47BE7);
  static const barSelected = Color(0xFF7950CE);

  static const heatLow = Color(0xFFDFCFFB);
  static const onHeatLow = Color(0xFF41246F);
  static const heatMedium = Color(0xFFB997EB);
  static const onHeatMedium = Color(0xFF281144);
  static const heatHigh = Color(0xFF6539B2);

  static const complete = Color(0xFF309676);
  static const inProgress = Color(0xFF9065E6);
  static const missed = Color(0xFFD47666);
  static const scheduled = Color(0xFFA397B4);

  static const heroStart = Color(0xFF392475);
  static const heroMiddle = Color(0xFF522D99);
  static const heroEnd = Color(0xFF7144BD);
  static const heroText = Color(0xFFF2E5FF);
  static const heroCaption = Color(0xFFF0DDFF);
  static const heroOrbit = Color(0x30E7CCFF);
  static const heroStar = Color(0xFFE7CAFF);
  static const ring = Color(0xFFE0BCFF);
  static const ringTrack = Color(0x35FFFFFF);

  static const levelBanner = Color(0xFF422679);
  static const onLevelBanner = Color(0xFFF1E1FF);

  static const authPanel = Color(0xFF42247B);
  static const authTile = Color(0xFF754BB6);
  static const authFlame = Color(0xFFFFD0BB);
  static const authText = Color(0xFFF0DFFF);

  static const scrim = Color(0x881A102B);
}

/// The five pastel pairs of the icon tiles.
enum AppTone {
  violet(Color(0xFFEEE7FF), Color(0xFF6039AF)),
  mint(Color(0xFFE2F5ED), Color(0xFF236B54)),
  coral(Color(0xFFFFEBE5), Color(0xFFA84131)),
  blue(Color(0xFFE7EFFF), Color(0xFF345B9B)),
  gold(Color(0xFFFFF2D9), Color(0xFF865B1C));

  new(this.background, this.foreground);

  final Color background;
  final Color foreground;
}
