import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:tracking/src/domain/entities/habit_log.dart';
import 'package:tracking/src/l10n/tracking_localizations.dart';
import 'package:tracking/src/presentation/cubit/tracking_cubit.dart';
import 'package:tracking/src/presentation/date_formats.dart';

/// The habits of one day, each with its check box.
class HabitRows extends StatelessWidget {
  const new({
    required this.habits,
    required this.date,
    required this.onOpen,
    super.key,
  });

  final List<Habit> habits;
  final LocalDate date;
  final ValueChanged<Habit> onOpen;

  @override
  Widget build(BuildContext context) {
    if (habits.isEmpty) {
      return EmptyText(TrackingLocalizations.of(context).noneScheduled);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final habit in habits)
          HabitRow(
            habit: habit,
            date: date,
            onOpen: () => onOpen(habit),
            divider: habit != habits.last,
          ),
      ],
    );
  }
}

/// A habit on [date]: tap it to open it, or its box to complete it.
class HabitRow extends StatelessWidget {
  const new({
    required this.habit,
    required this.date,
    required this.onOpen,
    this.divider = true,
    super.key,
  });

  final Habit habit;
  final LocalDate date;
  final VoidCallback onOpen;
  final bool divider;

  Future<void> _toggle(BuildContext context) async {
    final l10n = TrackingLocalizations.of(context);
    final done = await context.read<TrackingCubit>().toggle(habit, date);
    if (done == null || !context.mounted) return;
    showToast(context, done ? l10n.completed : l10n.undone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final colors = context.colors;
    final wide = context.isAtLeast(Breakpoint.sm);
    final log = context.watch<TrackingCubit>().state;
    final done = log.isDone(habit, date);
    return Box(
      border: divider ? BorderSide(color: colors.line) : BorderSide.none,
      sides: const {AxisDirection.down},
      padding: EdgeInsets.symmetric(horizontal: wide ? 20 : 16, vertical: 6),
      child: Row(
        spacing: wide ? 12 : 8,
        children: [
          Expanded(
            child: Tappable(
              onTap: onOpen,
              builder: (context, states) => ColorFade(
                color: states.hovered
                    ? colors.soft
                    : colors.soft.withValues(alpha: 0),
                builder: (color) => Box(
                  color: color,
                  radius: BorderRadius.circular(12),
                  minHeight: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _HabitSummary(habit: habit, showTime: wide),
                ),
              ),
            ),
          ),
          if (log.canToggle(habit, date))
            _CheckButton(
              done: done,
              label: done
                  ? l10n.undoHabit(habit.name)
                  : l10n.completeHabit(habit.name),
              onTap: () => _toggle(context),
            )
          else
            GhostButton.icon(
              icon: AppIcons.right,
              size: 16,
              semanticLabel: l10n.openHabit(habit.name),
              onTap: onOpen,
            ),
        ],
      ),
    );
  }
}

class _HabitSummary extends StatelessWidget {
  const new({required this.habit, required this.showTime});

  final Habit habit;
  final bool showTime;

  @override
  Widget build(BuildContext context) {
    final category = habit.category.label(HabitsLocalizations.of(context));
    final reminder = habit.reminder;
    return Row(
      spacing: 12,
      children: [
        IconTile(habit.icon.glyph, tone: habit.tone.colors),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(habit.name, style: AppTypography.bold),
              Text(
                showTime && reminder != null
                    ? '$category · ${context.timeOfDay(reminder)}'
                    : category,
                style: TextStyle(color: context.colors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CheckButton extends StatelessWidget {
  const new({required this.done, required this.label, required this.onTap});

  final bool done;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    label: label,
    toggled: done,
    builder: (context, states) => Box(
      color: states.hovered ? context.colors.soft : null,
      radius: BorderRadius.circular(12),
      width: 44,
      height: 44,
      child: Center(
        child: Box(
          color: done ? AppPalette.check : null,
          border: BorderSide(
            color: done ? AppPalette.check : AppPalette.checkBorder,
          ),
          radius: BorderRadius.circular(8),
          width: 25,
          height: 25,
          child: done
              ? const Center(
                  child: AppIcon(
                    AppIcons.check,
                    size: 15,
                    color: AppPalette.onBrand,
                  ),
                )
              : null,
        ),
      ),
    ),
  );
}

/// The rest of today's reminders, earliest first.
class ReminderList extends StatelessWidget {
  const new({required this.enabled, required this.onOpen, super.key});

  /// Whether the user has reminders turned on.
  final bool enabled;

  final ValueChanged<Habit> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final HabitLog(:upcomingReminders) = context.watch<TrackingCubit>().state;
    final inset = context.isAtLeast(Breakpoint.sm) ? 24.0 : 20.0;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!enabled)
            EmptyText(l10n.remindersOff)
          else if (upcomingReminders.isEmpty)
            EmptyText(l10n.remindersEmpty)
          else
            for (final habit in upcomingReminders)
              _ReminderRow(habit: habit, onTap: () => onOpen(habit)),
        ],
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const new({required this.habit, required this.onTap});

  final Habit habit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tappable(
      onTap: onTap,
      builder: (context, states) => Box(
        color: states.hovered ? colors.soft : null,
        radius: BorderRadius.circular(12),
        minHeight: 54,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          spacing: 12,
          children: [
            IconTile(
              AppIcons.clock,
              tone: habit.tone.colors,
              size: 36,
              iconSize: 17,
              radius: 8,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.name, style: AppTypography.bold),
                  Text(
                    context.timeOfDay(habit.reminder!),
                    style: TextStyle(color: colors.muted),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: AppIcon(AppIcons.right, size: 15, color: colors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
