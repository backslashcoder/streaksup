import 'package:achievements/achievements.dart';
import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/overview/hero_card.dart';
import 'package:streaksup_app/app/router/app_router.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:streaksup_app/app/shell/new_habit_button.dart';
import 'package:tracking/tracking.dart';

/// The start page: today at a glance, from every feature.
class OverviewPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lg = context.isAtLeast(Breakpoint.lg);
    final xl = context.isAtLeast(Breakpoint.xl);
    final log = context.watch<TrackingCubit>().state;
    final profile = context.watch<ProfileCubit>().state;
    final hour = context.read<Clock>().now().hour;
    final name = profile.name.split(' ').first;
    final progress = log.progressOn(log.today, of: log.active);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          eyebrow: context.longDate(log.today).toUpperCase(),
          title: hour < 12
              ? l10n.greetingMorning(name)
              : hour < 18
              ? l10n.greetingAfternoon(name)
              : l10n.greetingEvening(name),
          description: l10n.overviewSubtitle,
          action: const NewHabitButton(),
        ),
        ResponsiveGrid(
          columns: xl ? const [1.9, 1] : const [1],
          gap: xl ? 20 : 16,
          children: [
            HeroCard(done: progress.done, total: progress.planned),
            _Stats(log: log),
          ],
        ),
        const SizedBox(height: 20),
        ResponsiveGrid(
          columns: xl
              ? const [1.22, 1]
              : lg
              ? const [1.25, 1]
              : const [1],
          gap: 20,
          stretch: false,
          children: [
            Section(
              title: l10n.todaysHabits,
              description: l10n.todaysHabitsCaption,
              action: _ViewAll(onTap: () => context.go(Routes.habits)),
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: HabitRows(
                  habits: log.scheduledOn(log.today),
                  date: log.today,
                  onOpen: context.openHabit,
                ),
              ),
            ),
            Section(
              title: l10n.weeklyConsistency,
              description: l10n.weeklyChartCaption,
              action: const ChartPeriodSelect(),
              child: WeeklyChart(
                period: context.watch<ChartPeriodCubit>().state,
              ),
            ),
            Section(
              title: l10n.upcomingReminders,
              description: l10n.upcomingRemindersCaption,
              action: Box(
                color: context.colors.soft,
                radius: BorderRadius.circular(12),
                width: 40,
                height: 40,
                child: Center(
                  child: AppIcon(
                    AppIcons.bell,
                    size: 18,
                    color: context.colors.accent,
                  ),
                ),
              ),
              child: ReminderList(
                enabled: profile.remindersEnabled,
                onOpen: context.openHabit,
              ),
            ),
            Section(
              title: l10n.recentAchievements,
              action: _ViewAll(onTap: () => context.go(Routes.achievements)),
              child: RecentAchievements(
                onTap: () => context.go(Routes.achievements),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ViewAll extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GhostButton(
    label: context.l10n.viewAll,
    trailing: AppIcons.arrow,
    onTap: onTap,
  );
}

class _Stats extends StatelessWidget {
  const new({required this.log});

  final HabitLog log;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ResponsiveGrid(
      columns: context.isAtLeast(Breakpoint.xl) ? const [1] : const [1, 1, 1],
      gap: context.isAtLeast(Breakpoint.sm) ? 12 : 8,
      children: [
        StatCard(
          compact: true,
          title: l10n.currentStreak,
          value: l10n.streakDays(log.streaks().current),
          caption: l10n.currentStreakCaption,
          icon: AppIcons.flame,
          tone: AppTone.coral,
        ),
        StatCard(
          compact: true,
          title: l10n.totalCompletions,
          value: '${log.totalCompletions}',
          caption: l10n.totalCompletionsCaption,
          icon: AppIcons.check,
          tone: AppTone.mint,
        ),
        StatCard(
          compact: true,
          title: l10n.weeklyConsistency,
          value: l10n.percent(log.percentOn(log.lastDays(7))),
          caption: l10n.weeklyConsistencyCaption,
          icon: AppIcons.chart,
          tone: AppTone.violet,
        ),
      ],
    );
  }
}
