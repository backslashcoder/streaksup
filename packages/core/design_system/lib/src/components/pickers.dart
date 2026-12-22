import 'package:design_system/src/components/pressable.dart';
import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/icons/habit_icon.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/habit_color.dart';
import 'package:flutter/widgets.dart';

/// Chooses the colour of a habit.
class ColorSwatchPicker extends StatelessWidget {
  const new({
    required this.selected,
    required this.onChanged,
    required this.semanticLabelOf,
    super.key,
  });

  final HabitColor selected;
  final ValueChanged<HabitColor> onChanged;

  /// The name of a colour, for screen readers.
  final String Function(HabitColor color) semanticLabelOf;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final color in HabitColor.values)
          Pressable(
            onPressed: () => onChanged(color),
            selected: color == selected,
            semanticLabel: semanticLabelOf(color),
            borderRadius: AppRadii.pill,
            pressedScale: 0.92,
            child: _Swatch(
              swatch: color.of(context),
              selected: color == selected,
            ),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const new({required this.swatch, required this.selected});

  final HabitSwatch swatch;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    return AnimatedContainer(
      duration: motion.short,
      curve: AppMotion.standard,
      width: 48,
      height: 48,
      padding: EdgeInsets.all(selected ? 3 : 5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: swatch.base.withValues(alpha: selected ? 1 : 0),
          width: 2,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: swatch.base),
        child: AnimatedOpacity(
          duration: motion.crossfade,
          opacity: selected ? 1 : 0,
          child: Icon(AppIcons.check, size: 20, color: swatch.onBase),
        ),
      ),
    );
  }
}

/// Chooses the icon of a habit. Put it in a scroll view.
class IconPicker extends StatelessWidget {
  const new({
    required this.selected,
    required this.onChanged,
    required this.semanticLabelOf,
    this.color = HabitColor.ember,
    super.key,
  });

  final HabitIcon selected;
  final ValueChanged<HabitIcon> onChanged;

  /// The name of an icon, for screen readers.
  final String Function(HabitIcon icon) semanticLabelOf;

  /// The habit's colour, shown on the selected icon.
  final HabitColor color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final swatch = color.of(context);
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final icon in HabitIcon.values)
          Pressable(
            onPressed: () => onChanged(icon),
            selected: icon == selected,
            semanticLabel: semanticLabelOf(icon),
            pressedScale: 0.92,
            child: AnimatedContainer(
              duration: context.motion.short,
              curve: AppMotion.standard,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: icon == selected
                    ? swatch.container
                    : colors.surfaceSunken,
                borderRadius: AppRadii.md,
                border: Border.all(
                  color: icon == selected ? swatch.base : colors.surfaceSunken,
                  width: 2,
                ),
              ),
              child: Icon(
                icon.data,
                size: 24,
                color: icon == selected
                    ? swatch.onContainer
                    : colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
