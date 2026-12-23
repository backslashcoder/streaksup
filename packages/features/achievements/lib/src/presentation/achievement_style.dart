import 'package:achievements/src/domain/entities/achievement.dart';
import 'package:achievements/src/l10n/achievements_localizations.dart';
import 'package:design_system/design_system.dart';

extension AchievementStyle on Achievement {
  String name(AchievementsLocalizations l10n) => switch (this) {
    Achievement.firstStep => l10n.firstStepName,
    Achievement.onARoll => l10n.onARollName,
    Achievement.habitBuilder => l10n.habitBuilderName,
    Achievement.twoWeeksStrong => l10n.twoWeeksName,
    Achievement.centurion => l10n.centurionName,
    Achievement.unstoppable => l10n.unstoppableName,
  };

  String description(AchievementsLocalizations l10n) => switch (this) {
    Achievement.firstStep => l10n.firstStepDescription,
    Achievement.onARoll => l10n.onARollDescription,
    Achievement.habitBuilder => l10n.habitBuilderDescription,
    Achievement.twoWeeksStrong => l10n.twoWeeksDescription,
    Achievement.centurion => l10n.centurionDescription,
    Achievement.unstoppable => l10n.unstoppableDescription,
  };

  AppIcons get icon => switch (this) {
    Achievement.firstStep => AppIcons.spark,
    Achievement.onARoll => AppIcons.flame,
    Achievement.habitBuilder => AppIcons.habits,
    Achievement.twoWeeksStrong => AppIcons.bolt,
    Achievement.centurion => AppIcons.target,
    Achievement.unstoppable => AppIcons.trophy,
  };

  AppTone get tone => switch (this) {
    Achievement.firstStep => AppTone.violet,
    Achievement.onARoll => AppTone.coral,
    Achievement.habitBuilder => AppTone.mint,
    Achievement.twoWeeksStrong => AppTone.gold,
    Achievement.centurion => AppTone.blue,
    Achievement.unstoppable => AppTone.violet,
  };
}
