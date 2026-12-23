import 'dart:math';

import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:tracking/src/domain/entities/habit_log.dart';
import 'package:tracking/src/l10n/tracking_localizations.dart';
import 'package:tracking/src/presentation/cubit/tracking_cubit.dart';
import 'package:tracking/src/presentation/cubit/view_cubits.dart';
import 'package:tracking/src/presentation/date_formats.dart';

/// The menu that chooses the week of the charts.
class ChartPeriodSelect extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    return IntrinsicWidth(
      child: AppSelect(
        label: l10n.chartPeriod,
        values: ChartPeriod.values,
        value: context.watch<ChartPeriodCubit>().state,
        labelOf: (period) => switch (period) {
          .last => l10n.periodLast,
          .previous => l10n.periodPrevious,
          .earlier => l10n.periodEarlier,
        },
        onChanged: context.read<ChartPeriodCubit>().select,
      ),
    );
  }
}

/// One bar for each day of a week. Tap a bar to read its figures.
class WeeklyChart extends StatefulWidget {
  const new({this.habit, this.period = ChartPeriod.last, super.key});

  /// Only this habit, or all of them.
  final Habit? habit;
  final ChartPeriod period;

  @override
  State<WeeklyChart> createState() => _WeeklyChartState();
}

class _WeeklyChartState extends State<WeeklyChart> {
  LocalDate? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final colors = context.colors;
    final log = context.watch<TrackingCubit>().state;
    final habits = widget.habit == null ? null : [widget.habit!];
    final days = log.lastDays(
      7,
      end: log.today.addDays(-widget.period.daysAgo),
    );
    final focus = days.contains(_selected) ? _selected! : days.last;
    final progress = log.progressOn(focus, of: habits);
    final axis = AppTypography.tiny.copyWith(color: colors.muted);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.isAtLeast(Breakpoint.sm) ? 24 : 16,
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 134,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 37,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final mark in const ['100%', '50%', '0%'])
                          AppText(mark, style: axis),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: CustomPaint(
                    painter: _GridPainter(colors.line),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final day in days)
                          Expanded(
                            child: _Bar(
                              date: day,
                              progress: log.progressOn(day, of: habits),
                              selected: day == focus,
                              onTap: () => setState(() => _selected = day),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 37, top: 8),
            child: Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: AppText(
                      context.weekdayName(day),
                      textAlign: TextAlign.center,
                      style: axis.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Box(
            border: BorderSide(color: colors.line),
            sides: const {AxisDirection.up},
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    const Dot(color: AppPalette.barSelected, size: 8),
                    Text(
                      l10n.habitCompletion,
                      style: TextStyle(color: colors.muted),
                    ),
                  ],
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.barSummary(
                      context.weekdayName(focus),
                      progress.done,
                      progress.planned,
                    ),
                    style: AppTypography.semibold.copyWith(
                      color: colors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const new({
    required this.date,
    required this.progress,
    required this.selected,
    required this.onTap,
  });

  final LocalDate date;
  final DayProgress progress;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (:done, :planned) = progress;
    // An empty day still shows a sliver.
    final height = planned == 0 ? .03 : max(.03, done / planned);
    return Tappable(
      onTap: onTap,
      radius: 6,
      selected: selected,
      label: TrackingLocalizations.of(context)
          .barLabel(context.fullDate(date), done, planned),
      builder: (context, states) => ColorFade(
        color: selected
            ? AppPalette.barSelected
            : states.hovered
            ? AppPalette.barHover
            : AppPalette.bar,
        builder: (color) => AnimatedFractionallySizedBox(
          duration: context.motion(const Duration(milliseconds: 150)),
          alignment: Alignment.bottomCenter,
          widthFactor: .53,
          heightFactor: height,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 40),
              child: Box(
                color: color,
                radius: const BorderRadius.vertical(top: Radius.circular(6)),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dashed lines at 0, 50 and 100 percent.
class _GridPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final share in const [0, .5, 1]) {
      final y = ((size.height - 1) * share).floorToDouble();
      for (var x = 0.0; x < size.width; x += 5) {
        canvas.drawRect(Rect.fromLTWH(x, y, 3, 1), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.color != color;
}
