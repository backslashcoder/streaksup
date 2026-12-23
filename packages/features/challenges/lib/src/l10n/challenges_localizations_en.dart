// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'challenges_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ChallengesLocalizationsEn extends ChallengesLocalizations {
  ChallengesLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Challenges';

  @override
  String get subtitle => 'A little structure to help you build momentum.';

  @override
  String get tabActive => 'Active';

  @override
  String get tabDiscover => 'Discover';

  @override
  String get tabCompleted => 'Completed';

  @override
  String get emptyActive => 'No active challenges yet.';

  @override
  String get emptyDiscover => 'No discover challenges yet.';

  @override
  String get emptyCompleted => 'No completed challenges yet.';

  @override
  String duration(int days) {
    return '$days days';
  }

  @override
  String get join => 'Join challenge';

  @override
  String get tryAgain => 'Try again';

  @override
  String get joined => 'Challenge joined.';

  @override
  String progress(int done, int days) {
    return '$done of $days days complete';
  }

  @override
  String get progressLabel => 'Progress';

  @override
  String get showUpName => 'Show Up for 7';

  @override
  String get showUpDescription =>
      'Complete at least one habit each day and build a little momentum.';

  @override
  String get mindfulName => 'Mindful Mornings';

  @override
  String get mindfulDescription =>
      'Start your day with a moment of intention and mindfulness.';

  @override
  String get energyName => 'Everyday Energy';

  @override
  String get energyDescription =>
      'Make movement a part of your day, one step at a time.';

  @override
  String get pageName => 'Turn the Page';

  @override
  String get pageDescription =>
      'Set aside time to learn or read something every day.';
}
