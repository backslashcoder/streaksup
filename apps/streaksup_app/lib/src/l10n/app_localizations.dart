import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'StreaksUp'**
  String get appTitle;

  /// No description provided for @workspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get workspace;

  /// No description provided for @workspaceCaps.
  ///
  /// In en, this message translates to:
  /// **'WORKSPACE'**
  String get workspaceCaps;

  /// No description provided for @mainNavigation.
  ///
  /// In en, this message translates to:
  /// **'Main navigation'**
  String get mainNavigation;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'StreaksUp home'**
  String get home;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @myHabits.
  ///
  /// In en, this message translates to:
  /// **'My Habits'**
  String get myHabits;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @challenges.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get challenges;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @habitDetails.
  ///
  /// In en, this message translates to:
  /// **'Habit details'**
  String get habitDetails;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get tabHabits;

  /// No description provided for @tabProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get tabProgress;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @personalWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Personal workspace'**
  String get personalWorkspace;

  /// No description provided for @mottoFirst.
  ///
  /// In en, this message translates to:
  /// **'Small habits.'**
  String get mottoFirst;

  /// No description provided for @mottoSecond.
  ///
  /// In en, this message translates to:
  /// **'Bigger days.'**
  String get mottoSecond;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @upcomingReminders.
  ///
  /// In en, this message translates to:
  /// **'Upcoming reminders'**
  String get upcomingReminders;

  /// No description provided for @closeReminders.
  ///
  /// In en, this message translates to:
  /// **'Close reminders'**
  String get closeReminders;

  /// No description provided for @upcomingRemindersCaption.
  ///
  /// In en, this message translates to:
  /// **'A look at the rest of your day.'**
  String get upcomingRemindersCaption;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}.'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}.'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}.'**
  String greetingEvening(String name);

  /// No description provided for @overviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your consistency is paying off. Let’s make today count.'**
  String get overviewSubtitle;

  /// No description provided for @newHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get newHabit;

  /// No description provided for @todaysProgress.
  ///
  /// In en, this message translates to:
  /// **'TODAY’S PROGRESS'**
  String get todaysProgress;

  /// No description provided for @heroCountLead.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} habits'**
  String heroCountLead(int done, int total);

  /// No description provided for @heroCountTail.
  ///
  /// In en, this message translates to:
  /// **'complete'**
  String get heroCountTail;

  /// No description provided for @heroNone.
  ///
  /// In en, this message translates to:
  /// **'Add a habit to take your first step.'**
  String get heroNone;

  /// No description provided for @heroAll.
  ///
  /// In en, this message translates to:
  /// **'You showed up for every habit today.'**
  String get heroAll;

  /// No description provided for @heroSome.
  ///
  /// In en, this message translates to:
  /// **'Small steps add up. Keep showing up for yourself.'**
  String get heroSome;

  /// No description provided for @heroComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get heroComplete;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String streakDays(int count);

  /// No description provided for @currentStreakCaption.
  ///
  /// In en, this message translates to:
  /// **'Keep the momentum'**
  String get currentStreakCaption;

  /// No description provided for @totalCompletions.
  ///
  /// In en, this message translates to:
  /// **'Total completions'**
  String get totalCompletions;

  /// No description provided for @totalCompletionsCaption.
  ///
  /// In en, this message translates to:
  /// **'Habits checked off'**
  String get totalCompletionsCaption;

  /// No description provided for @weeklyConsistency.
  ///
  /// In en, this message translates to:
  /// **'Weekly consistency'**
  String get weeklyConsistency;

  /// No description provided for @weeklyConsistencyCaption.
  ///
  /// In en, this message translates to:
  /// **'Across the last 7 days'**
  String get weeklyConsistencyCaption;

  /// No description provided for @todaysHabits.
  ///
  /// In en, this message translates to:
  /// **'Today’s habits'**
  String get todaysHabits;

  /// No description provided for @todaysHabitsCaption.
  ///
  /// In en, this message translates to:
  /// **'A little progress goes a long way.'**
  String get todaysHabitsCaption;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @weeklyChartCaption.
  ///
  /// In en, this message translates to:
  /// **'How you showed up this week.'**
  String get weeklyChartCaption;

  /// No description provided for @recentAchievements.
  ///
  /// In en, this message translates to:
  /// **'Recent achievements'**
  String get recentAchievements;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the StreaksUp demo.'**
  String get welcome;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'StreaksUp couldn’t start'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Reload the page to try again.'**
  String get startupErrorBody;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This address doesn’t lead anywhere.'**
  String get notFoundBody;

  /// No description provided for @backToOverview.
  ///
  /// In en, this message translates to:
  /// **'Back to Overview'**
  String get backToOverview;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
