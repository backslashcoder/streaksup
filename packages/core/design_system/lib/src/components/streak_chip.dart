import 'package:design_system/src/components/animated_counter.dart';
import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/widgets.dart';

/// A flame and the length of a streak.
class StreakChip extends StatelessWidget {
  const new({
    required this.streak,
    required this.semanticLabel,
    this.isMilestone = false,
    super.key,
  });

  final int streak;

  /// Such as "5 day streak".
  final String semanticLabel;

  /// Shows the ember to saffron gradient, on the day of a milestone.
  final bool isMilestone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = streak > 0;
    final foreground = isMilestone
        ? colors.onAccent
        : active
        ? colors.onPrimaryContainer
        : colors.textSecondary;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: active ? colors.primaryContainer : colors.surfaceSunken,
          gradient: isMilestone ? colors.milestoneGradient : null,
          borderRadius: AppRadii.sm,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xxs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xxs,
            children: [
              Icon(
                active ? AppIcons.flameFill : AppIcons.flame,
                size: 16,
                color: foreground,
              ),
              AnimatedCounter(
                value: streak,
                style: AppTypography.labelMedium.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
