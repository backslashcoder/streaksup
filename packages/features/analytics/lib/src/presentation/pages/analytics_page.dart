import 'package:analytics/src/l10n/analytics_localizations.dart';
import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:tracking/tracking.dart';

/// The figures and charts over time.
class AnalyticsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AnalyticsLocalizations.of(context);
    final log = context.watch<TrackingCubit>().state;
    final month = log.lastDays(30);
    final firstDay = log.habits
        .map((habit) => habit.start)
        .fold(log.today, (first, start) => start < first ? start : first);
    final streaks = log.streaks();
    final best = _best(log, month);
    String percent(int value) => l10n.percent(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: l10n.title, description: l10n.subtitle),
        ResponsiveGrid(
          columns: context.isAtLeast(Breakpoint.xl)
              ? const [1, 1, 1]
              : context.isAtLeast(Breakpoint.sm)
              ? const [1, 1]
              : const [1],
          gap: 12,
          children: [
            StatCard(
              title: l10n.weeklyConsistency,
              value: percent(log.percentOn(log.lastDays(7))),
              caption: l10n.last7Days,
              icon: AppIcons.chart,
              tone: AppTone.violet,
            ),
            StatCard(
              title: l10n.monthlyConsistency,
              value: percent(log.percentOn(month)),
              caption: l10n.last30Days,
              icon: AppIcons.calendar,
              tone: AppTone.blue,
            ),
            StatCard(
              title: l10n.overallCompletion,
              value: percent(
                log.percentOn(log.lastDays(firstDay.daysUntil(log.today) + 1)),
              ),
              caption: l10n.allScheduledDays,
              icon: AppIcons.check,
              tone: AppTone.mint,
            ),
            StatCard(
              title: l10n.currentStreak,
              value: l10n.days(streaks.current),
              caption: l10n.currentStreakCaption,
              icon: AppIcons.flame,
              tone: AppTone.coral,
            ),
            StatCard(
              title: l10n.longestStreak,
              value: l10n.days(streaks.longest),
              caption: l10n.longestStreakCaption,
              icon: AppIcons.bolt,
              tone: AppTone.gold,
            ),
            StatCard(
              title: l10n.bestHabit,
              value: best == null
                  ? '—'
                  : percent(log.percentOn(month, of: [best])),
              caption: best?.name ?? l10n.noActiveHabits,
              icon: best?.icon.glyph ?? AppIcons.spark,
              tone: best?.tone.colors ?? AppTone.violet,
            ),
          ],
        ),
        const SizedBox(height: 20),
        ResponsiveGrid(
          columns: context.isAtLeast(Breakpoint.xl) ? const [1, 1] : const [1],
          gap: 20,
          children: [
            Section(
              title: l10n.weeklyTrend,
              description: l10n.weeklyTrendCaption,
              action: const ChartPeriodSelect(),
              child: WeeklyChart(
                period: context.watch<ChartPeriodCubit>().state,
              ),
            ),
            Section(
              title: l10n.heatmap,
              description: l10n.heatmapCaption,
              child: const _Heatmap(),
            ),
          ],
        ),
      ],
    );
  }

  /// The active habit with the best month. The first one wins a tie.
  static Habit? _best(HabitLog log, List<LocalDate> month) {
    Habit? best;
    var bestPercent = -1;
    for (final habit in log.active) {
      final percent = log.percentOn(month, of: [habit]);
      if (percent <= bestPercent) continue;
      best = habit;
      bestPercent = percent;
    }
    return best;
  }
}

/// The last four weeks, darker where more was done.
class _Heatmap extends StatefulWidget {
  const new();

  @override
  State<_Heatmap> createState() => _HeatmapState();
}

class _HeatmapState extends State<_Heatmap> {
  late LocalDate _selected = context.read<TrackingCubit>().state.today;

  @override
  Widget build(BuildContext context) {
    final l10n = AnalyticsLocalizations.of(context);
    final log = context.watch<TrackingCubit>().state;
    final progress = log.progressOn(_selected);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.isAtLeast(Breakpoint.sm) ? 24 : 20,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ResponsiveGrid(
            columns: const [1, 1, 1, 1, 1, 1, 1],
            gap: 4,
            children: [
              for (final date in log.lastDays(28))
                _HeatmapCell(
                  date: date,
                  progress: log.progressOn(date),
                  selected: date == _selected,
                  onTap: () => setState(() => _selected = date),
                ),
            ],
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.heatmapSummary(
                context.shortDate(_selected),
                progress.done,
                progress.planned,
              ),
              style: AppTypography.semibold.copyWith(
                color: context.colors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeatmapCell extends StatelessWidget {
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
    final colors = context.colors;
    final (:done, :planned) = progress;
    final share = planned == 0 ? 0 : done / planned;
    final (background, foreground) = switch (share) {
      0 => (colors.soft, colors.muted),
      < .5 => (AppPalette.heatLow, AppPalette.onHeatLow),
      < .8 => (AppPalette.heatMedium, AppPalette.onHeatMedium),
      _ => (AppPalette.heatHigh, AppPalette.onBrand),
    };
    return Tappable(
      onTap: onTap,
      radius: 8,
      selected: selected,
      label: AnalyticsLocalizations.of(context)
          .heatmapDay(context.fullDate(date), done, planned),
      builder: (context, _) => Box(
        color: background,
        border: selected ? BorderSide(color: colors.accent) : BorderSide.none,
        radius: BorderRadius.circular(8),
        // The selected day has a second line around it.
        shadows: selected
            ? [BoxShadow(color: colors.accent, spreadRadius: 1)]
            : null,
        minHeight: 44,
        child: Center(
          heightFactor: 1,
          child: Text(
            '${date.day}',
            style: AppTypography.semibold.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
