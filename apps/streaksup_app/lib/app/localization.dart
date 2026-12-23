import 'package:achievements/achievements.dart';
import 'package:analytics/analytics.dart';
import 'package:auth/auth.dart';
import 'package:challenges/challenges.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:habits/habits.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/src/l10n/app_localizations.dart';
import 'package:tracking/tracking.dart';

export 'package:streaksup_app/src/l10n/app_localizations.dart'
    show AppLocalizations;

/// The languages the app offers. Every package needs an ARB file for each.
const List<Locale> supportedLocales = AppLocalizations.supportedLocales;

/// The strings of the app and of every feature package.
const localizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  AchievementsLocalizations.delegate,
  AnalyticsLocalizations.delegate,
  AuthLocalizations.delegate,
  ChallengesLocalizations.delegate,
  HabitsLocalizations.delegate,
  ProfileLocalizations.delegate,
  TrackingLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension LocalizationContext on BuildContext {
  /// The app's own strings. Feature strings come from their own packages.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
