import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:tracking/src/domain/entities/habit_log.dart';
import 'package:tracking/src/l10n/tracking_localizations.dart';
import 'package:tracking/src/presentation/cubit/tracking_cubit.dart';
import 'package:tracking/src/presentation/date_formats.dart';

enum _DayState {
  complete(AppPalette.complete),
  inProgress(AppPalette.inProgress),
  missed(AppPalette.missed),
  scheduled(AppPalette.scheduled),
  none(Color(0x00000000));

  new(this.color);

  factory of(DayProgress progress, {required bool isPast}) =>
      switch (progress) {
        (done: 0, planned: 0) => none,
        (done: 0, planned: _) => isPast ? missed : scheduled,
        (:final done, :final planned) =>
          done == planned ? complete : inProgress,
      };

  final Color color;

  String label(TrackingLocalizations l10n) => switch (this) {
    complete => l10n.stateComplete,
    inProgress => l10n.stateInProgress,
    missed => l10n.stateMissed,
    scheduled => l10n.stateScheduled,
    none => l10n.stateNone,
  };
}

/// A month of days, each marked with how it went.
class MonthCalendar extends StatefulWidget {
  const new({
    required this.selected,
    required this.onSelect,
    this.habit,
    super.key,
  });

  final LocalDate selected;
  final ValueChanged<LocalDate> onSelect;

  /// Only this habit, or all of them.
  final Habit? habit;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late LocalDate _month = LocalDate(
    widget.selected.year,
    widget.selected.month,
    1,
  );

  /// A month starts at most 31 days after the one before.
  void _showNext() {
    final next = _month.addDays(31);
    setState(() => _month = LocalDate(next.year, next.month, 1));
  }

  void _showPrevious() {
    final previous = _month.addDays(-1);
    setState(() => _month = LocalDate(previous.year, previous.month, 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final colors = context.colors;
    final wide = context.isAtLeast(Breakpoint.sm);
    final log = context.watch<TrackingCubit>().state;
    final habits = widget.habit == null ? null : [widget.habit!];
    final first = _month.addDays(1 - _month.weekday.isoNumber);
    final gap = wide ? 8.0 : 2.0;
    return Padding(
      padding: EdgeInsets.all(wide ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  context.monthName(_month),
                  style: AppTypography.display(18, height: 28 / 18),
                ),
              ),
              GhostButton.icon(
                icon: AppIcons.left,
                semanticLabel: l10n.previousMonth,
                onTap: _showPrevious,
              ),
              GhostButton.icon(
                icon: AppIcons.right,
                semanticLabel: l10n.nextMonth,
                onTap: _showNext,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: gap,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    context.weekdayName(first.addDays(i)),
                    textAlign: TextAlign.center,
                    style: (wide ? AppTypography.body : AppTypography.tiny)
                        .copyWith(
                          color: colors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
            ],
          ),
          SizedBox(height: gap + 8),
          for (var week = 0; week < 6; week++)
            Padding(
              padding: EdgeInsets.only(bottom: week < 5 ? gap : 0),
              child: Row(
                spacing: gap,
                children: [
                  for (var day = 0; day < 7; day++)
                    Expanded(
                      child: _day(log, first.addDays(week * 7 + day), habits),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          const _Legend(),
        ],
      ),
    );
  }

  Widget _day(HabitLog log, LocalDate date, List<Habit>? habits) => _DayCell(
    date: date,
    state: _DayState.of(
      log.progressOn(date, of: habits),
      isPast: date < log.today,
    ),
    selected: date == widget.selected,
    inMonth: date.month == _month.month,
    onTap: () => widget.onSelect(date),
  );
}

class _DayCell extends StatelessWidget {
  const new({
    required this.date,
    required this.state,
    required this.selected,
    required this.inMonth,
    required this.onTap,
  });

  final LocalDate date;
  final _DayState state;
  final bool selected;
  final bool inMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final colors = context.colors;
    return Tappable(
      onTap: onTap,
      radius: 8,
      selected: selected,
      label: l10n.dayLabel(context.fullDate(date), state.label(l10n)),
      builder: (context, states) => Box(
        color: selected
            ? AppPalette.brand
            : states.hovered
            ? colors.soft
            : null,
        border: BorderSide(
          color: selected
              ? AppPalette.brand
              : inMonth
              ? colors.line
              : const Color(0x00000000),
        ),
        radius: BorderRadius.circular(8),
        minHeight: context.isAtLeast(Breakpoint.sm) ? 56 : 44,
        child: Center(
          heightFactor: 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Text(
                '${date.day}',
                style: AppTypography.semibold.copyWith(
                  color: selected
                      ? AppPalette.onBrand
                      : inMonth
                      ? colors.ink
                      : colors.muted,
                ),
              ),
              Dot(color: selected ? AppPalette.onBrand : state.color, size: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        for (final state in _DayState.values)
          if (state != _DayState.none)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Dot(color: state.color, size: 8),
                Text(
                  state.label(l10n),
                  style: TextStyle(color: context.colors.muted),
                ),
              ],
            ),
      ],
    );
  }
}
