import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'challenges_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ChallengesLocalizations
/// returned by `ChallengesLocalizations.of(context)`.
///
/// Applications need to include `ChallengesLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/challenges_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ChallengesLocalizations.localizationsDelegates,
///   supportedLocales: ChallengesLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ChallengesLocalizations.supportedLocales
/// property.
abstract class ChallengesLocalizations {
  ChallengesLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ChallengesLocalizations of(BuildContext context) {
    return Localizations.of<ChallengesLocalizations>(
      context,
      ChallengesLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ChallengesLocalizations> delegate =
      _ChallengesLocalizationsDelegate();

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
  /// **'Challenges'**
  String get title;

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'A little structure to help you build momentum.'**
  String get subtitle;

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get tabDiscover;

  /// No description provided for @tabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tabCompleted;

  /// No description provided for @emptyActive.
  ///
  /// In en, this message translates to:
  /// **'No active challenges yet.'**
  String get emptyActive;

  /// No description provided for @emptyDiscover.
  ///
  /// In en, this message translates to:
  /// **'No discover challenges yet.'**
  String get emptyDiscover;

  /// No description provided for @emptyCompleted.
  ///
  /// In en, this message translates to:
  /// **'No completed challenges yet.'**
  String get emptyCompleted;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String duration(int days);

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join challenge'**
  String get join;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @joined.
  ///
  /// In en, this message translates to:
  /// **'Challenge joined.'**
  String get joined;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {days} days complete'**
  String progress(int done, int days);

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressLabel;

  /// No description provided for @showUpName.
  ///
  /// In en, this message translates to:
  /// **'Show Up for 7'**
  String get showUpName;

  /// No description provided for @showUpDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete at least one habit each day and build a little momentum.'**
  String get showUpDescription;

  /// No description provided for @mindfulName.
  ///
  /// In en, this message translates to:
  /// **'Mindful Mornings'**
  String get mindfulName;

  /// No description provided for @mindfulDescription.
  ///
  /// In en, this message translates to:
  /// **'Start your day with a moment of intention and mindfulness.'**
  String get mindfulDescription;

  /// No description provided for @energyName.
  ///
  /// In en, this message translates to:
  /// **'Everyday Energy'**
  String get energyName;

  /// No description provided for @energyDescription.
  ///
  /// In en, this message translates to:
  /// **'Make movement a part of your day, one step at a time.'**
  String get energyDescription;

  /// No description provided for @pageName.
  ///
  /// In en, this message translates to:
  /// **'Turn the Page'**
  String get pageName;

  /// No description provided for @pageDescription.
  ///
  /// In en, this message translates to:
  /// **'Set aside time to learn or read something every day.'**
  String get pageDescription;
}

class _ChallengesLocalizationsDelegate
    extends LocalizationsDelegate<ChallengesLocalizations> {
  const _ChallengesLocalizationsDelegate();

  @override
  Future<ChallengesLocalizations> load(Locale locale) {
    return SynchronousFuture<ChallengesLocalizations>(
      lookupChallengesLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_ChallengesLocalizationsDelegate old) => false;
}

ChallengesLocalizations lookupChallengesLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ChallengesLocalizationsEn();
  }

  throw FlutterError(
    'ChallengesLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
