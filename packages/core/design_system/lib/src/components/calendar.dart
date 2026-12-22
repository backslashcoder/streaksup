import 'package:design_system/src/components/pressable.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:design_system/src/tokens/habit_color.dart';
import 'package:flutter/material.dart';

/// The one-letter name of an ISO weekday (1 is Monday) in the app's language.
String _narrowWeekday(BuildContext context, int isoWeekday) =>
    MaterialLocalizations.of(context).narrowWeekdays[isoWeekday % 7];

/// The seven ISO weekdays, starting with [first].
List<int> _weekFrom(int first) => [
  for (var i = 0; i < 7; i++) (first - 1 + i) % 7 + 1,
];

/// How [CalendarMonth] shows a day. Each state has its own shape, so that
/// colour is never the only difference.
enum CalendarDayState {
  /// Not scheduled.
  none,

  /// Scheduled and still open: outlined.
  scheduled,

  /// Filled.
  completed,

  /// Dimmed, with a short bar below the number.
  missed,

  /// Completed without being scheduled: a dot below the number.
  extra,

  /// In the future, or before the habit started.
  disabled,
}

/// One month of a habit's history.
class CalendarMonth extends StatelessWidget {
  const new({
    required this.year,
    required this.month,
    required this.stateOf,
    required this.semanticLabelOf,
    this.onDayPressed,
    this.today,
    this.firstWeekday = DateTime.monday,
    this.color = HabitColor.ember,
    super.key,
  });

  final int year;
  final int month;

  /// The state of a day of the month, counted from 1.
  final CalendarDayState Function(int day) stateOf;

  /// What a screen reader says for a day, such as "5 June, completed".
  final String Function(int day) semanticLabelOf;

  /// Called for any day that is not [CalendarDayState.disabled].
  final ValueChanged<int>? onDayPressed;

  /// The current day of the month, if it is in this month.
  final int? today;

  /// ISO number of the first column, where 1 is Monday.
  final int firstWeekday;
  final HabitColor color;

  @override
  Widget build(BuildContext context) {
    // UTC, so that daylight saving cannot change the number of days.
    final dayCount = DateTime.utc(year, month + 1, 0).day;
    final offset = (DateTime.utc(year, month).weekday - firstWeekday) % 7;
    final rows = (offset + dayCount + 6) ~/ 7;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final weekday in _weekFrom(firstWeekday))
                Expanded(
                  child: Text(
                    _narrowWeekday(context, weekday),
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        for (var row = 0; row < rows; row++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: switch (row * 7 + column - offset + 1) {
                    final day when day >= 1 && day <= dayCount => _day(day),
                    _ => const SizedBox(height: 48),
                  },
                ),
            ],
          ),
      ],
    );
  }

  Widget _day(int day) {
    final state = stateOf(day);
    final onPressed = onDayPressed;
    return _CalendarDay(
      day: day,
      state: state,
      color: color,
      isToday: day == today,
      semanticLabel: semanticLabelOf(day),
      onPressed: onPressed == null || state == CalendarDayState.disabled
          ? null
          : () => onPressed(day),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const new({
    required this.day,
    required this.state,
    required this.color,
    required this.isToday,
    required this.semanticLabel,
    required this.onPressed,
  });

  final int day;
  final CalendarDayState state;
  final HabitColor color;
  final bool isToday;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final swatch = color.of(context);
    final textColor = switch (state) {
      CalendarDayState.completed => swatch.onBase,
      CalendarDayState.scheduled ||
      CalendarDayState.extra => colors.textPrimary,
      CalendarDayState.none || CalendarDayState.missed => colors.textSecondary,
      CalendarDayState.disabled => colors.textDisabled,
    };
    final cell = SizedBox(
      height: 48,
      child: Center(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: AnimatedContainer(
            duration: context.motion.short,
            curve: AppMotion.standard,
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: state == CalendarDayState.completed
                  ? swatch.base
                  : swatch.base.withValues(alpha: 0),
              border: state == CalendarDayState.scheduled
                  ? Border.all(color: swatch.base, width: 1.5)
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$day',
                  style: AppTypography.bodyMedium.copyWith(
                    color: textColor,
                    fontWeight: isToday ? FontWeight.w700 : null,
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                ),
                if (state == CalendarDayState.missed ||
                    state == CalendarDayState.extra)
                  Positioned(
                    bottom: 3,
                    child: Container(
                      width: state == CalendarDayState.missed ? 12 : 5,
                      height: state == CalendarDayState.missed ? 2 : 5,
                      decoration: BoxDecoration(
                        color: state == CalendarDayState.missed
                            ? colors.textSecondary
                            : swatch.base,
                        borderRadius: AppRadii.pill,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (onPressed == null) {
      return Semantics(
        label: semanticLabel,
        excludeSemantics: true,
        child: cell,
      );
    }
    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      pressedScale: 0.92,
      child: cell,
    );
  }
}

/// Weeks as columns of coloured cells. It fills in from the left when it
/// appears.
class CalendarHeatmap extends StatelessWidget {
  const new({required this.weeks, required this.semanticLabel, super.key});

  /// The strongest level.
  static const maxLevel = 4;

  /// Oldest week first. Each week has seven levels from 0 to [maxLevel], or
  /// null for a day with nothing scheduled.
  final List<List<int?>> weeks;

  /// A summary for screen readers.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: semanticLabel,
      image: true,
      child: RepaintBoundary(
        child: AspectRatio(
          aspectRatio: weeks.isEmpty ? 1 : weeks.length / 7,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: context.motion.long * 2,
            builder: (context, reveal, _) => CustomPaint(
              painter: _HeatmapPainter(
                weeks: weeks,
                reveal: reveal,
                empty: colors.divider,
                levels: [
                  for (var level = 0; level <= maxLevel; level++)
                    Color.lerp(
                      colors.progressTrack,
                      colors.success,
                      level / maxLevel,
                    )!,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  const new({
    required this.weeks,
    required this.reveal,
    required this.empty,
    required this.levels,
  });

  final List<List<int?>> weeks;
  final double reveal;
  final Color empty;
  final List<Color> levels;

  @override
  void paint(Canvas canvas, Size size) {
    if (weeks.isEmpty) return;
    final pitch = size.width / weeks.length;
    final gap = pitch * 0.16;
    final radius = Radius.circular(pitch * 0.22);
    final paint = Paint();
    for (final (column, week) in weeks.indexed) {
      // Each column fades in over a third of the time, one after another.
      final start = column / weeks.length * (2 / 3);
      final opacity = ((reveal - start) * 3).clamp(0.0, 1.0);
      if (opacity == 0) continue;
      for (final (row, level) in week.indexed) {
        final cell = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            column * pitch + gap / 2,
            row * pitch + gap / 2,
            pitch - gap,
            pitch - gap,
          ),
          radius,
        );
        if (level == null) {
          // Outlined, to differ from a day where nothing was done.
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = empty.withValues(alpha: empty.a * opacity);
          canvas.drawRRect(cell.deflate(0.5), paint);
        } else {
          final color = levels[level];
          paint
            ..style = PaintingStyle.fill
            ..color = color.withValues(alpha: color.a * opacity);
          canvas.drawRRect(cell, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) =>
      old.reveal != reveal ||
      old.weeks != weeks ||
      old.empty != empty ||
      old.levels.last != levels.last;
}

/// Chooses days of the week.
class WeekdayPicker extends StatelessWidget {
  const new({
    required this.selected,
    required this.onChanged,
    required this.semanticLabelOf,
    this.firstWeekday = DateTime.monday,
    super.key,
  });

  /// ISO numbers, where 1 is Monday.
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  /// The full name of a weekday, for screen readers.
  final String Function(int isoWeekday) semanticLabelOf;
  final int firstWeekday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        for (final weekday in _weekFrom(firstWeekday))
          Expanded(
            child: Pressable(
              onPressed: () => onChanged(
                selected.contains(weekday)
                    ? selected.difference({weekday})
                    : {...selected, weekday},
              ),
              selected: selected.contains(weekday),
              semanticLabel: semanticLabelOf(weekday),
              pressedScale: 0.92,
              child: SizedBox(
                height: 48,
                child: Center(
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.5,
                    child: AnimatedContainer(
                      duration: context.motion.short,
                      curve: AppMotion.standard,
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected.contains(weekday)
                            ? colors.primary
                            : colors.surface,
                        border: Border.all(
                          color: selected.contains(weekday)
                              ? colors.primary
                              : colors.border,
                        ),
                      ),
                      child: Text(
                        _narrowWeekday(context, weekday),
                        style: AppTypography.labelLarge.copyWith(
                          color: selected.contains(weekday)
                              ? colors.onPrimary
                              : colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
