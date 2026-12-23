import 'package:design_system/src/foundation/box.dart';
import 'package:design_system/src/foundation/tappable.dart';
import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_shadows.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';

/// The filled button for the main action.
class PrimaryButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onTap,
    this.icon,
    this.iconSize = 18,
    super.key,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onTap;
  final AppIcons? icon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final button = Tappable(
      onTap: onTap,
      builder: (context, states) => AnimatedScale(
        scale: states.pressed ? .98 : 1,
        duration: context.motion(const Duration(milliseconds: 150)),
        child: ColorFade(
          color: states.hovered ? AppPalette.brandHover : AppPalette.brand,
          builder: (color) => Box(
            color: color,
            radius: BorderRadius.circular(12),
            shadows: AppShadows.button,
            minHeight: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _ButtonContent(
              color: AppPalette.onBrand,
              children: [
                if (icon case final icon?) AppIcon(icon, size: iconSize),
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
          ),
        ),
      ),
    );
    // Even a full opacity makes a layer, which moves edges off the pixels.
    return onTap == null ? Opacity(opacity: .6, child: button) : button;
  }
}

/// The quiet button: only its text and icons until it is hovered.
class GhostButton extends StatelessWidget {
  const new({
    required this.onTap,
    this.label,
    this.leading,
    this.trailing,
    this.semanticLabel,
    this.leadingSize = 16,
    this.trailingSize = 16,
    this.width,
    this.background,
    this.color,
    this.border,
    this.shadows,
    this.selected,
    super.key,
  });

  /// A square button with only an [icon].
  const new icon({
    required AppIcons icon,
    required String this.semanticLabel,
    required this.onTap,
    double size = 20,
    this.background,
    this.border,
    this.selected,
    super.key,
  }) : label = null,
       leading = icon,
       leadingSize = size,
       trailing = null,
       trailingSize = 16,
       width = 44,
       color = null,
       shadows = null;

  final VoidCallback? onTap;
  final String? label;
  final AppIcons? leading;
  final AppIcons? trailing;
  final String? semanticLabel;
  final double leadingSize;
  final double trailingSize;
  final double? width;

  /// Transparent if null.
  final Color? background;

  /// The accent colour if null.
  final Color? color;

  final Color? border;
  final List<BoxShadow>? shadows;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = color ?? colors.accent;
    return Tappable(
      onTap: onTap,
      label: semanticLabel,
      selected: selected,
      focusColor: foreground,
      builder: (context, states) => ColorFade(
        color: states.hovered
            ? colors.soft
            : background ?? colors.soft.withValues(alpha: 0),
        builder: (color) => Box(
          color: color,
          radius: BorderRadius.circular(12),
          border: border == null ? BorderSide.none : BorderSide(color: border!),
          shadows: shadows,
          width: width,
          minHeight: 44,
          padding: EdgeInsets.symmetric(horizontal: label == null ? 0 : 12),
          child: _ButtonContent(
            color: foreground,
            children: [
              if (leading case final icon?) AppIcon(icon, size: leadingSize),
              if (label case final label?) Flexible(child: Text(label)),
              if (trailing case final icon?) AppIcon(icon, size: trailingSize),
            ],
          ),
        ),
      ),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const new({required this.color, required this.children});

  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    heightFactor: 1,
    child: DefaultTextStyle(
      style: AppTypography.semibold.copyWith(color: color),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: children,
      ),
    ),
  );
}
