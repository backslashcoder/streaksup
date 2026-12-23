import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:tracking/src/l10n/tracking_localizations.dart';
import 'package:tracking/src/presentation/cubit/tracking_cubit.dart';
import 'package:tracking/src/presentation/pages/calendar_page.dart';

/// One habit: its figures and its history.
class HabitDetailPage extends StatelessWidget {
  const new({
    required this.habitId,
    required this.onBack,
    required this.onOpenHabit,
    super.key,
  });

  final HabitId habitId;
  final VoidCallback onBack;
  final ValueChanged<Habit> onOpenHabit;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final log = context.watch<TrackingCubit>().state;
    final habit = log.find(habitId);
    final back = Transform.translate(
      offset: const Offset(-12, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: GhostButton(
          label: l10n.habitsTitle,
          leading: AppIcons.left,
          onTap: onBack,
        ),
      ),
    );
    if (habit == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          back,
          Panel(child: EmptyText(l10n.habitNotFound)),
        ],
      );
    }
    final category = habit.category.label(HabitsLocalizations.of(context));
    final streaks = log.streaks(of: [habit]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        back,
        const SizedBox(height: 8),
        PageHeader(
          title: habit.name,
          description: habit.description.isEmpty ? category : habit.description,
          action: _Actions(habit: habit),
        ),
        ResponsiveGrid(
          columns: context.isAtLeast(Breakpoint.sm)
              ? const [1, 1, 1]
              : const [1],
          gap: 12,
          children: [
            StatCard(
              title: l10n.currentStreak,
              value: l10n.days(streaks.current),
              caption: category,
              icon: AppIcons.flame,
              tone: AppTone.coral,
            ),
            StatCard(
              title: l10n.longestStreak,
              value: l10n.days(streaks.longest),
              caption: l10n.personalBest,
              icon: AppIcons.bolt,
              tone: AppTone.gold,
            ),
            StatCard(
              title: l10n.completion,
              value: l10n.percent(log.percentOn(log.lastDays(30), of: [habit])),
              caption: l10n.last30Days,
              icon: habit.icon.glyph,
              tone: habit.tone.colors,
            ),
          ],
        ),
        const SizedBox(height: 20),
        HistorySection(
          title: l10n.completionHistory,
          habit: habit,
          onOpenHabit: onOpenHabit,
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const new({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        GhostButton(
          label: habit.isArchived ? l10n.restoreHabit : l10n.archiveHabit,
          onTap: () =>
              setHabitArchived(context, habit, isArchived: !habit.isArchived),
        ),
        PrimaryButton(
          label: l10n.editHabit,
          icon: AppIcons.edit,
          iconSize: 16,
          onTap: () => showHabitEditor(
            context,
            habit: habit,
            today: context.read<TrackingCubit>().state.today,
          ),
        ),
      ],
    );
  }
}

/// Archives or restores [habit], and says so.
Future<void> setHabitArchived(
  BuildContext context,
  Habit habit, {
  required bool isArchived,
}) async {
  final l10n = TrackingLocalizations.of(context);
  final saved = await context.read<HabitsCubit>().save(
    habit.withArchived(isArchived: isArchived),
  );
  if (!saved || !context.mounted) return;
  showToast(context, isArchived ? l10n.habitArchived : l10n.habitRestored);
}
