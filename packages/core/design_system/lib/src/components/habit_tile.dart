import 'package:design_system/src/components/completion_check.dart';
import 'package:design_system/src/components/pressable.dart';
import 'package:design_system/src/components/streak_chip.dart';
import 'package:design_system/src/icons/habit_icon.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:design_system/src/tokens/habit_color.dart';
import 'package:flutter/widgets.dart';

/// One habit in a list. Tapping the tile opens it; tapping the check
/// completes it.
class HabitTile extends StatelessWidget {
  const new({
    required this.title,
    required this.icon,
    required this.color,
    this.subtitle,
    this.streak,
    this.streakLabel,
    this.isMilestone = false,
    this.completed = false,
    this.onToggle,
    this.showCheck = true,
    this.onTap,
    this.onLongPress,
    super.key,
  }) : assert(
         streak == null || streakLabel != null,
         'streakLabel describes the streak to screen readers',
       );

  final String title;
  final String? subtitle;
  final HabitIcon icon;
  final HabitColor color;

  /// Null hides the streak.
  final int? streak;

  /// Such as "5 day streak". Read by screen readers.
  final String? streakLabel;
  final bool isMilestone;
  final bool completed;

  /// Null disables the check, for a future day or an archived habit.
  final ValueChanged<bool>? onToggle;

  /// False in lists that only manage habits.
  final bool showCheck;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final swatch = color.of(context);
    return AnimatedContainer(
      duration: motion.short,
      curve: AppMotion.standard,
      decoration: BoxDecoration(
        color: completed ? colors.surfaceSunken : colors.surface,
        borderRadius: AppRadii.lg,
        border: Border.all(
          color: completed ? colors.surfaceSunken : colors.border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Pressable(
              onPressed: onTap,
              onLongPress: onLongPress,
              borderRadius: AppRadii.lg,
              pressedScale: 0.97,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: swatch.container,
                        borderRadius: AppRadii.md,
                      ),
                      child: Icon(
                        icon.data,
                        size: 24,
                        color: swatch.onContainer,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.xxs / 2,
                        children: [
                          Text(
                            title,
                            style: AppTypography.titleSmall.copyWith(
                              color: completed
                                  ? colors.textSecondary
                                  : colors.textPrimary,
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: AppTypography.caption.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (streak != null)
                      StreakChip(
                        streak: streak!,
                        semanticLabel: streakLabel!,
                        isMilestone: isMilestone,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (showCheck)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xxs),
              child: CompletionCheck(
                value: completed,
                onChanged: onToggle,
                color: color,
                semanticLabel: title,
              ),
            ),
        ],
      ),
    );
  }
}
