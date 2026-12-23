import 'package:design_system/design_system.dart';
import 'package:habits/src/domain/entities/habit.dart';
import 'package:habits/src/l10n/habits_localizations.dart';

extension HabitIconStyle on HabitIcon {
  AppIcons get glyph => switch (this) {
    HabitIcon.sun => AppIcons.sun,
    HabitIcon.book => AppIcons.book,
    HabitIcon.drop => AppIcons.drop,
    HabitIcon.walk => AppIcons.walk,
    HabitIcon.moon => AppIcons.moon,
    HabitIcon.target => AppIcons.target,
    HabitIcon.spark => AppIcons.spark,
  };

  String label(HabitsLocalizations l10n) => switch (this) {
    HabitIcon.sun => l10n.iconSun,
    HabitIcon.book => l10n.iconBook,
    HabitIcon.drop => l10n.iconDrop,
    HabitIcon.walk => l10n.iconWalk,
    HabitIcon.moon => l10n.iconMoon,
    HabitIcon.target => l10n.iconTarget,
    HabitIcon.spark => l10n.iconSpark,
  };
}

extension HabitToneStyle on HabitTone {
  AppTone get colors => switch (this) {
    HabitTone.violet => AppTone.violet,
    HabitTone.mint => AppTone.mint,
    HabitTone.coral => AppTone.coral,
    HabitTone.blue => AppTone.blue,
    HabitTone.gold => AppTone.gold,
  };

  String label(HabitsLocalizations l10n) => switch (this) {
    HabitTone.violet => l10n.toneViolet,
    HabitTone.mint => l10n.toneMint,
    HabitTone.coral => l10n.toneCoral,
    HabitTone.blue => l10n.toneBlue,
    HabitTone.gold => l10n.toneGold,
  };
}

extension HabitCategoryStyle on HabitCategory {
  String label(HabitsLocalizations l10n) => switch (this) {
    HabitCategory.mindfulness => l10n.categoryMindfulness,
    HabitCategory.learning => l10n.categoryLearning,
    HabitCategory.health => l10n.categoryHealth,
    HabitCategory.movement => l10n.categoryMovement,
    HabitCategory.personal => l10n.categoryPersonal,
  };
}
