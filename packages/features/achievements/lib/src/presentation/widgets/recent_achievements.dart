import 'package:achievements/src/domain/entities/achievement.dart';
import 'package:achievements/src/l10n/achievements_localizations.dart';
import 'package:achievements/src/presentation/achievement_style.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking/tracking.dart';

/// The last two unlocked achievements, for the overview.
class RecentAchievements extends StatelessWidget {
  const new({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AchievementsLocalizations.of(context);
    final colors = context.colors;
    final unlocked = Achievement.unlocked(context.watch<TrackingCubit>().state);
    final inset = context.isAtLeast(Breakpoint.sm) ? 24.0 : 20.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(inset, 12, inset, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (unlocked.isEmpty) EmptyText(l10n.recentEmpty),
          for (final achievement in unlocked.reversed.take(2))
            Tappable(
              onTap: onTap,
              builder: (context, states) => Box(
                color: states.hovered ? colors.soft : null,
                radius: BorderRadius.circular(12),
                minHeight: 49,
                child: Row(
                  spacing: 12,
                  children: [
                    IconTile(achievement.icon, tone: achievement.tone),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            achievement.name(l10n),
                            style: AppTypography.bold,
                          ),
                          Text(
                            achievement.description(l10n),
                            style: TextStyle(color: colors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
