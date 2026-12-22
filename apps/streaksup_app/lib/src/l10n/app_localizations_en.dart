// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'StreaksUp';

  @override
  String placeholderBody(int phase) {
    return 'This screen arrives in phase $phase.';
  }

  @override
  String get startupErrorTitle => 'StreaksUp couldn\'t start';

  @override
  String get startupErrorBody =>
      'Close the app and open it again. If this keeps happening, reinstall the app.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String onboardingProgress(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get onboardingTitle1 => 'Small habits. Bigger days.';

  @override
  String get onboardingBody1 =>
      'Pick the few things that matter to you and check them off in seconds.';

  @override
  String get onboardingTitle2 => 'Streaks that respect your schedule.';

  @override
  String get onboardingBody2 =>
      'Choose the days that suit you. Days off never break your streak.';

  @override
  String get onboardingTitle3 => 'Watch consistency add up.';

  @override
  String get onboardingBody3 => 'See your calendar fill up, one day at a time.';
}
