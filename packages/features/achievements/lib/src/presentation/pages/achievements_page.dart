import 'package:achievements/src/domain/entities/achievement.dart';
import 'package:achievements/src/l10n/achievements_localizations.dart';
import 'package:achievements/src/presentation/achievement_style.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tracking/tracking.dart';

/// The level, every badge and the latest milestones.
class AchievementsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AchievementsLocalizations.of(context);
    final colors = context.colors;
    final log = context.watch<TrackingCubit>().state;
    final unlocked = Achievement.unlocked(log);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: l10n.title, description: l10n.subtitle),
        _LevelBanner(
          progress: LevelProgress.of(log),
          unlockedCount: unlocked.length,
        ),
        const SizedBox(height: 20),
        ResponsiveGrid(
          columns: context.isAtLeast(Breakpoint.lg)
              ? const [1, 1, 1]
              : const [1, 1],
          gap: 12,
          children: [
            for (final achievement in Achievement.values)
              _AchievementCard(
                achievement: achievement,
                isUnlocked: unlocked.contains(achievement),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Section(
          title: l10n.recentMilestones,
          child: unlocked.isEmpty
              ? EmptyText(l10n.noMilestones)
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: colors.muted),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        for (final achievement in unlocked.reversed.take(3))
                          _Milestone(
                            l10n.milestone(
                              achievement.name(l10n),
                              achievement.description(l10n),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// A list item whose bullet hangs in the margin.
class _Milestone extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: -16,
        top: 8,
        child: Dot(color: context.colors.muted, size: 5),
      ),
      Text(text),
    ],
  );
}

class _LevelBanner extends StatelessWidget {
  const new({required this.progress, required this.unlockedCount});

  final LevelProgress progress;
  final int unlockedCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AchievementsLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final caption = AppTypography.body.copyWith(
      color: AppPalette.onLevelBanner,
    );
    final level = Row(
      spacing: 16,
      children: [
        const IconTile.large(AppIcons.trophy, tone: AppTone.gold),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              AppText(
                l10n.level(progress.level),
                style: AppTypography.display(
                  24,
                  height: 32 / 24,
                ).copyWith(color: AppPalette.onBrand),
              ),
              Text(
                l10n.levelSummary(
                  NumberFormat.decimalPattern(locale).format(progress.xp),
                  unlockedCount,
                  Achievement.values.length,
                ),
                style: caption,
              ),
            ],
          ),
        ),
      ],
    );
    final meter = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Meter(value: progress.share, label: l10n.progressLabel),
        Text(
          l10n.xpToNext(progress.xpToNextLevel, progress.level + 1),
          style: caption,
        ),
      ],
    );
    return Box(
      color: AppPalette.levelBanner,
      radius: BorderRadius.circular(20),
      padding: const EdgeInsets.all(24),
      child: context.isAtLeast(Breakpoint.sm)
          ? Row(
              spacing: 20,
              children: [
                Expanded(child: level),
                Expanded(child: meter),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [level, meter],
            ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const new({required this.achievement, required this.isUnlocked});

  final Achievement achievement;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AchievementsLocalizations.of(context);
    return Panel(
      padding: EdgeInsets.all(context.isAtLeast(Breakpoint.sm) ? 20 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile.large(
            isUnlocked ? achievement.icon : AppIcons.lock,
            tone: isUnlocked ? achievement.tone : AppTone.violet,
          ),
          const SizedBox(height: 12),
          AppText(achievement.name(l10n), style: AppTypography.heading),
          const SizedBox(height: 4),
          Text(
            achievement.description(l10n),
            style: TextStyle(color: context.colors.muted),
          ),
          const SizedBox(height: 12),
          PillLabel(
            isUnlocked ? l10n.unlocked : l10n.locked,
            horizontalPadding: 10,
          ),
        ],
      ),
    );
  }
}
