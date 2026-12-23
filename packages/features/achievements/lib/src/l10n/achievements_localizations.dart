import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'achievements_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AchievementsLocalizations
/// returned by `AchievementsLocalizations.of(context)`.
///
/// Applications need to include `AchievementsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/achievements_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AchievementsLocalizations.localizationsDelegates,
///   supportedLocales: AchievementsLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AchievementsLocalizations.supportedLocales
/// property.
abstract class AchievementsLocalizations {
  AchievementsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AchievementsLocalizations of(BuildContext context) {
    return Localizations.of<AchievementsLocalizations>(
      context,
      AchievementsLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AchievementsLocalizations> delegate =
      _AchievementsLocalizationsDelegate();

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
  /// **'Achievements'**
  String get title;

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'Celebrate the milestones you’ve earned along the way.'**
  String get subtitle;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String level(int level);

  /// No description provided for @levelSummary.
  ///
  /// In en, this message translates to:
  /// **'{xp} total XP · {unlocked} of {total} unlocked'**
  String levelSummary(String xp, int unlocked, int total);

  /// No description provided for @xpToNext.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP to level {level}'**
  String xpToNext(int xp, int level);

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressLabel;

  /// No description provided for @unlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get unlocked;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @recentMilestones.
  ///
  /// In en, this message translates to:
  /// **'Recent milestones'**
  String get recentMilestones;

  /// No description provided for @milestone.
  ///
  /// In en, this message translates to:
  /// **'{name} · {description}'**
  String milestone(String name, String description);

  /// No description provided for @noMilestones.
  ///
  /// In en, this message translates to:
  /// **'Keep going to unlock your first badge.'**
  String get noMilestones;

  /// No description provided for @recentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your milestones will appear here.'**
  String get recentEmpty;

  /// No description provided for @firstStepName.
  ///
  /// In en, this message translates to:
  /// **'First Step'**
  String get firstStepName;

  /// No description provided for @firstStepDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete your first habit'**
  String get firstStepDescription;

  /// No description provided for @onARollName.
  ///
  /// In en, this message translates to:
  /// **'On a Roll'**
  String get onARollName;

  /// No description provided for @onARollDescription.
  ///
  /// In en, this message translates to:
  /// **'Reach a 7-day streak'**
  String get onARollDescription;

  /// No description provided for @habitBuilderName.
  ///
  /// In en, this message translates to:
  /// **'Habit Builder'**
  String get habitBuilderName;

  /// No description provided for @habitBuilderDescription.
  ///
  /// In en, this message translates to:
  /// **'Log 25 habit completions'**
  String get habitBuilderDescription;

  /// No description provided for @twoWeeksName.
  ///
  /// In en, this message translates to:
  /// **'Two Weeks Strong'**
  String get twoWeeksName;

  /// No description provided for @twoWeeksDescription.
  ///
  /// In en, this message translates to:
  /// **'Reach a 14-day streak'**
  String get twoWeeksDescription;

  /// No description provided for @centurionName.
  ///
  /// In en, this message translates to:
  /// **'Centurion'**
  String get centurionName;

  /// No description provided for @centurionDescription.
  ///
  /// In en, this message translates to:
  /// **'Log 100 habit completions'**
  String get centurionDescription;

  /// No description provided for @unstoppableName.
  ///
  /// In en, this message translates to:
  /// **'Unstoppable'**
  String get unstoppableName;

  /// No description provided for @unstoppableDescription.
  ///
  /// In en, this message translates to:
  /// **'Reach a 30-day streak'**
  String get unstoppableDescription;
}

class _AchievementsLocalizationsDelegate
    extends LocalizationsDelegate<AchievementsLocalizations> {
  const _AchievementsLocalizationsDelegate();

  @override
  Future<AchievementsLocalizations> load(Locale locale) {
    return SynchronousFuture<AchievementsLocalizations>(
      lookupAchievementsLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AchievementsLocalizationsDelegate old) => false;
}

AchievementsLocalizations lookupAchievementsLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AchievementsLocalizationsEn();
  }

  throw FlutterError(
    'AchievementsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
