import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'habits_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of HabitsLocalizations
/// returned by `HabitsLocalizations.of(context)`.
///
/// Applications need to include `HabitsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/habits_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: HabitsLocalizations.localizationsDelegates,
///   supportedLocales: HabitsLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the HabitsLocalizations.supportedLocales
/// property.
abstract class HabitsLocalizations {
  HabitsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static HabitsLocalizations of(BuildContext context) {
    return Localizations.of<HabitsLocalizations>(context, HabitsLocalizations)!;
  }

  static const LocalizationsDelegate<HabitsLocalizations> delegate =
      _HabitsLocalizationsDelegate();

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
  /// **'My Habits'**
  String get title;

  /// No description provided for @categoryMindfulness.
  ///
  /// In en, this message translates to:
  /// **'Mindfulness'**
  String get categoryMindfulness;

  /// No description provided for @categoryLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get categoryLearning;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryMovement.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get categoryMovement;

  /// No description provided for @categoryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// No description provided for @createHabit.
  ///
  /// In en, this message translates to:
  /// **'Create a habit'**
  String get createHabit;

  /// No description provided for @editHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabit;

  /// No description provided for @editorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start small and make it yours.'**
  String get editorSubtitle;

  /// No description provided for @closeEditor.
  ///
  /// In en, this message translates to:
  /// **'Close habit editor'**
  String get closeEditor;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get nameLabel;

  /// No description provided for @namePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Read 10 pages'**
  String get namePlaceholder;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @descriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do?'**
  String get descriptionPlaceholder;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @frequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequencyLabel;

  /// No description provided for @frequencyDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get frequencyDaily;

  /// No description provided for @frequencyWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get frequencyWeekdays;

  /// No description provided for @frequencyCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get frequencyCustom;

  /// No description provided for @repeatOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat on'**
  String get repeatOn;

  /// No description provided for @startDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDateLabel;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder (optional)'**
  String get reminderLabel;

  /// No description provided for @clearReminder.
  ///
  /// In en, this message translates to:
  /// **'Clear reminder'**
  String get clearReminder;

  /// No description provided for @iconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get iconLabel;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorLabel;

  /// No description provided for @iconOption.
  ///
  /// In en, this message translates to:
  /// **'{icon} icon'**
  String iconOption(String icon);

  /// No description provided for @colorOption.
  ///
  /// In en, this message translates to:
  /// **'{color} color'**
  String colorOption(String color);

  /// No description provided for @iconSun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get iconSun;

  /// No description provided for @iconBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get iconBook;

  /// No description provided for @iconDrop.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get iconDrop;

  /// No description provided for @iconWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get iconWalk;

  /// No description provided for @iconMoon.
  ///
  /// In en, this message translates to:
  /// **'Moon'**
  String get iconMoon;

  /// No description provided for @iconTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get iconTarget;

  /// No description provided for @iconSpark.
  ///
  /// In en, this message translates to:
  /// **'Spark'**
  String get iconSpark;

  /// No description provided for @toneViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get toneViolet;

  /// No description provided for @toneMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get toneMint;

  /// No description provided for @toneCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get toneCoral;

  /// No description provided for @toneBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get toneBlue;

  /// No description provided for @toneGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get toneGold;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @saveHabit.
  ///
  /// In en, this message translates to:
  /// **'Save habit'**
  String get saveHabit;

  /// No description provided for @habitAdded.
  ///
  /// In en, this message translates to:
  /// **'New habit added.'**
  String get habitAdded;

  /// No description provided for @habitUpdated.
  ///
  /// In en, this message translates to:
  /// **'Habit updated.'**
  String get habitUpdated;
}

class _HabitsLocalizationsDelegate
    extends LocalizationsDelegate<HabitsLocalizations> {
  const _HabitsLocalizationsDelegate();

  @override
  Future<HabitsLocalizations> load(Locale locale) {
    return SynchronousFuture<HabitsLocalizations>(
      lookupHabitsLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_HabitsLocalizationsDelegate old) => false;
}

HabitsLocalizations lookupHabitsLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return HabitsLocalizationsEn();
  }

  throw FlutterError(
    'HabitsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
