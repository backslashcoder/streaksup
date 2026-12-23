import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:tracking/src/l10n/tracking_localizations.dart';
import 'package:tracking/src/presentation/cubit/tracking_cubit.dart';
import 'package:tracking/src/presentation/date_formats.dart';
import 'package:tracking/src/presentation/widgets/habit_row.dart';
import 'package:tracking/src/presentation/widgets/month_calendar.dart';
import 'package:tracking/src/presentation/widgets/weekly_chart.dart';

/// Every habit, month by month.
class CalendarPage extends StatelessWidget {
  const new({required this.onOpenHabit, super.key});

  final ValueChanged<Habit> onOpenHabit;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: l10n.title, description: l10n.calendarSubtitle),
        HistorySection(title: l10n.habitCalendar, onOpenHabit: onOpenHabit),
      ],
    );
  }
}

/// The month calendar beside the habits of the selected day.
class HistorySection extends StatefulWidget {
  const new({
    required this.title,
    required this.onOpenHabit,
    this.habit,
    super.key,
  });

  final String title;
  final ValueChanged<Habit> onOpenHabit;

  /// Only this habit, with its weekly chart, or all of them.
  final Habit? habit;

  @override
  State<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends State<HistorySection> {
  late LocalDate _date = context.read<TrackingCubit>().state.today;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final log = context.watch<TrackingCubit>().state;
    final habit = widget.habit;
    final habits = log.scheduledOn(_date, of: habit == null ? null : [habit]);
    final done = habits.where((habit) => log.isDone(habit, _date)).length;
    return ResponsiveGrid(
      columns: context.isAtLeast(Breakpoint.lg) ? const [1.4, 1] : const [1],
      gap: 20,
      stretch: false,
      children: [
        Section(
          title: widget.title,
          child: MonthCalendar(
            selected: _date,
            onSelect: (date) => setState(() => _date = date),
            habit: habit,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            Section(
              title: context.dayHeading(_date),
              description: l10n.dayProgress(done, habits.length),
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: HabitRows(
                  habits: habits,
                  date: _date,
                  onOpen: widget.onOpenHabit,
                ),
              ),
            ),
            if (habit != null)
              Section(
                title: l10n.weeklyProgress,
                child: WeeklyChart(habit: habit),
              ),
          ],
        ),
      ],
    );
  }
}
