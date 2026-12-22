import 'package:design_system/src/components/pressable.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';

/// The main action of a screen. Use at most one per screen.
class PrimaryButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.loading = false,
    super.key,
  }) : _destructive = false;

  /// For an action that destroys data. Belongs in a confirmation.
  const new destructive({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.loading = false,
    super.key,
  }) : _destructive = true;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Whether the button fills the available width.
  final bool expand;

  /// Shows a spinner and ignores presses, without changing the size.
  final bool loading;

  final bool _destructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _ButtonFrame(
      label: label,
      onPressed: onPressed,
      icon: icon,
      expand: expand,
      loading: loading,
      background: _destructive ? colors.error : colors.primary,
      foreground: _destructive ? colors.onError : colors.onPrimary,
    );
  }
}

/// An action that supports the main one.
class SecondaryButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.loading = false,
    super.key,
  }) : _tonal = false;

  /// A tinted fill instead of an outline.
  const new tonal({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.loading = false,
    super.key,
  }) : _tonal = true;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool loading;
  final bool _tonal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _ButtonFrame(
      label: label,
      onPressed: onPressed,
      icon: icon,
      expand: expand,
      loading: loading,
      background: _tonal ? colors.primaryContainer : colors.surface,
      foreground: _tonal ? colors.onPrimaryContainer : colors.textPrimary,
      border: _tonal ? null : colors.border,
    );
  }
}

/// The least prominent action, such as "Skip".
class AppTextButton extends StatelessWidget {
  const new({required this.label, required this.onPressed, super.key});

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onPressed: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: onPressed == null ? colors.textDisabled : colors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How prominent an [AppIconButton] is.
enum AppIconButtonStyle { standard, tonal, filled }

/// A button with only an icon. [label] is read by screen readers and shown on
/// a long press.
class AppIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.style = AppIconButtonStyle.standard,
    super.key,
  });

  final IconData icon;
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final AppIconButtonStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (style) {
      AppIconButtonStyle.standard => (null, colors.textPrimary),
      AppIconButtonStyle.tonal => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      AppIconButtonStyle.filled => (colors.primary, colors.onPrimary),
    };
    final enabled = onPressed != null;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: label,
        pressedScale: 0.92,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: enabled || background == null
                ? background
                : colors.surfaceSunken,
            borderRadius: AppRadii.md,
          ),
          child: Icon(
            icon,
            size: 24,
            color: enabled ? foreground : colors.textDisabled,
          ),
        ),
      ),
    );
  }
}

class _ButtonFrame extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    required this.icon,
    required this.expand,
    required this.loading,
    required this.background,
    required this.foreground,
    this.border,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool loading;
  final Color background;
  final Color foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final AppColors(:surfaceSunken, :textDisabled) = context.colors;
    final disabled = onPressed == null && !loading;
    final color = disabled ? textDisabled : foreground;

    return Pressable(
      onPressed: loading ? null : onPressed,
      child: AnimatedContainer(
        duration: context.motion.short,
        constraints: BoxConstraints(
          minHeight: 52,
          minWidth: expand ? double.infinity : 0,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: disabled ? surfaceSunken : background,
          borderRadius: AppRadii.md,
          border: border == null ? null : Border.all(color: border!),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Kept in place while loading, so the button keeps its size and
            // its name.
            Opacity(
              opacity: loading ? 0 : 1,
              alwaysIncludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.xs,
                children: [
                  if (icon != null) Icon(icon, size: 20, color: color),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.labelLarge.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
            if (loading)
              SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: color,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
