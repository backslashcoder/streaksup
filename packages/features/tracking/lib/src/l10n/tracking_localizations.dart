import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'tracking_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of TrackingLocalizations
/// returned by `TrackingLocalizations.of(context)`.
///
/// Applications need to include `TrackingLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/tracking_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: TrackingLocalizations.localizationsDelegates,
///   supportedLocales: TrackingLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the TrackingLocalizations.supportedLocales
/// property.
abstract class TrackingLocalizations {
  TrackingLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static TrackingLocalizations of(BuildContext context) {
    return Localizations.of<TrackingLocalizations>(
      context,
      TrackingLocalizations,
    )!;
  }

  static const LocalizationsDelegate<TrackingLocalizations> delegate =
      _TrackingLocalizationsDelegate();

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

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get title;

  /// No description provided for @habitsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Habits'**
  String get habitsTitle;

  /// No description provided for @habitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Make room for the routines that matter.'**
  String get habitsSubtitle;

  /// No description provided for @routinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your routines'**
  String get routinesTitle;

  /// No description provided for @routinesCount.
  ///
  /// In en, this message translates to:
  /// **'{active} active · {archived} archived'**
  String routinesCount(int active, int archived);

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActive;

  /// No description provided for @filterArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get filterArchived;

  /// No description provided for @searchHabits.
  ///
  /// In en, this message translates to:
  /// **'Search habits'**
  String get searchHabits;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @filterByCategory.
  ///
  /// In en, this message translates to:
  /// **'Filter by category'**
  String get filterByCategory;

  /// No description provided for @completion30Days.
  ///
  /// In en, this message translates to:
  /// **'{percent}% completion (30 days)'**
  String completion30Days(int percent);

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak'**
  String dayStreak(int days);

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreHabit.
  ///
  /// In en, this message translates to:
  /// **'Restore habit'**
  String get restoreHabit;

  /// No description provided for @archiveHabit.
  ///
  /// In en, this message translates to:
  /// **'Archive habit'**
  String get archiveHabit;

  /// No description provided for @editHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabit;

  /// No description provided for @habitRestored.
  ///
  /// In en, this message translates to:
  /// **'Habit restored.'**
  String get habitRestored;

  /// No description provided for @habitArchived.
  ///
  /// In en, this message translates to:
  /// **'Habit archived.'**
  String get habitArchived;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No habits match this view.'**
  String get noMatches;

  /// No description provided for @noneScheduled.
  ///
  /// In en, this message translates to:
  /// **'No habits scheduled here.'**
  String get noneScheduled;

  /// No description provided for @completeHabit.
  ///
  /// In en, this message translates to:
  /// **'Complete {name}'**
  String completeHabit(String name);

  /// No description provided for @undoHabit.
  ///
  /// In en, this message translates to:
  /// **'Undo {name}'**
  String undoHabit(String name);

  /// No description provided for @openHabit.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String openHabit(String name);

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Habit completed. Nice work!'**
  String get completed;

  /// No description provided for @undone.
  ///
  /// In en, this message translates to:
  /// **'Completion undone.'**
  String get undone;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get longestStreak;

  /// No description provided for @personalBest.
  ///
  /// In en, this message translates to:
  /// **'Personal best'**
  String get personalBest;

  /// No description provided for @completion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get completion;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String days(int count);

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @calendarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See what you’ve done and what’s coming up.'**
  String get calendarSubtitle;

  /// No description provided for @habitCalendar.
  ///
  /// In en, this message translates to:
  /// **'Habit calendar'**
  String get habitCalendar;

  /// No description provided for @completionHistory.
  ///
  /// In en, this message translates to:
  /// **'Completion history'**
  String get completionHistory;

  /// No description provided for @weeklyProgress.
  ///
  /// In en, this message translates to:
  /// **'Weekly progress'**
  String get weeklyProgress;

  /// No description provided for @dayProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} scheduled habits complete'**
  String dayProgress(int done, int planned);

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @stateComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get stateComplete;

  /// No description provided for @stateInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get stateInProgress;

  /// No description provided for @stateMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get stateMissed;

  /// No description provided for @stateScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get stateScheduled;

  /// No description provided for @stateNone.
  ///
  /// In en, this message translates to:
  /// **'No habits'**
  String get stateNone;

  /// No description provided for @dayLabel.
  ///
  /// In en, this message translates to:
  /// **'{date}: {state}'**
  String dayLabel(String date, String state);

  /// No description provided for @barLabel.
  ///
  /// In en, this message translates to:
  /// **'{date}: {done} of {planned} completed'**
  String barLabel(String date, int done, int planned);

  /// No description provided for @habitCompletion.
  ///
  /// In en, this message translates to:
  /// **'Habit completion'**
  String get habitCompletion;

  /// No description provided for @barSummary.
  ///
  /// In en, this message translates to:
  /// **'{day} · {done}/{planned} done'**
  String barSummary(String day, int done, int planned);

  /// No description provided for @chartPeriod.
  ///
  /// In en, this message translates to:
  /// **'Weekly chart period'**
  String get chartPeriod;

  /// No description provided for @periodLast.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get periodLast;

  /// No description provided for @periodPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous 7 days'**
  String get periodPrevious;

  /// No description provided for @periodEarlier.
  ///
  /// In en, this message translates to:
  /// **'14 days earlier'**
  String get periodEarlier;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are turned off.'**
  String get remindersOff;

  /// No description provided for @remindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing else on your schedule today.'**
  String get remindersEmpty;

  /// No description provided for @habitNotFound.
  ///
  /// In en, this message translates to:
  /// **'This habit no longer exists.'**
  String get habitNotFound;
}

class _TrackingLocalizationsDelegate
    extends LocalizationsDelegate<TrackingLocalizations> {
  const _TrackingLocalizationsDelegate();

  @override
  Future<TrackingLocalizations> load(Locale locale) {
    return SynchronousFuture<TrackingLocalizations>(
      lookupTrackingLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_TrackingLocalizationsDelegate old) => false;
}

TrackingLocalizations lookupTrackingLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return TrackingLocalizationsEn();
  }

  throw FlutterError(
    'TrackingLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
