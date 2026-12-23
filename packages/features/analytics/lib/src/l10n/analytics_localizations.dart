import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'analytics_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AnalyticsLocalizations
/// returned by `AnalyticsLocalizations.of(context)`.
///
/// Applications need to include `AnalyticsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/analytics_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AnalyticsLocalizations.localizationsDelegates,
///   supportedLocales: AnalyticsLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AnalyticsLocalizations.supportedLocales
/// property.
abstract class AnalyticsLocalizations {
  AnalyticsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AnalyticsLocalizations of(BuildContext context) {
    return Localizations.of<AnalyticsLocalizations>(
      context,
      AnalyticsLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AnalyticsLocalizations> delegate =
      _AnalyticsLocalizationsDelegate();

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
  /// **'Analytics'**
  String get title;

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'A clearer picture of how you’re showing up.'**
  String get subtitle;

  /// No description provided for @weeklyConsistency.
  ///
  /// In en, this message translates to:
  /// **'Weekly consistency'**
  String get weeklyConsistency;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @monthlyConsistency.
  ///
  /// In en, this message translates to:
  /// **'Monthly consistency'**
  String get monthlyConsistency;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @overallCompletion.
  ///
  /// In en, this message translates to:
  /// **'Overall completion'**
  String get overallCompletion;

  /// No description provided for @allScheduledDays.
  ///
  /// In en, this message translates to:
  /// **'All scheduled days'**
  String get allScheduledDays;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @currentStreakCaption.
  ///
  /// In en, this message translates to:
  /// **'Days with at least one completion'**
  String get currentStreakCaption;

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get longestStreak;

  /// No description provided for @longestStreakCaption.
  ///
  /// In en, this message translates to:
  /// **'Your personal best'**
  String get longestStreakCaption;

  /// No description provided for @bestHabit.
  ///
  /// In en, this message translates to:
  /// **'Best performing habit'**
  String get bestHabit;

  /// No description provided for @noActiveHabits.
  ///
  /// In en, this message translates to:
  /// **'No active habits yet'**
  String get noActiveHabits;

  /// No description provided for @weeklyTrend.
  ///
  /// In en, this message translates to:
  /// **'Weekly trend'**
  String get weeklyTrend;

  /// No description provided for @weeklyTrendCaption.
  ///
  /// In en, this message translates to:
  /// **'Select a bar to see that day’s activity.'**
  String get weeklyTrendCaption;

  /// No description provided for @heatmap.
  ///
  /// In en, this message translates to:
  /// **'Activity heatmap'**
  String get heatmap;

  /// No description provided for @heatmapCaption.
  ///
  /// In en, this message translates to:
  /// **'Completion density over the last 28 days.'**
  String get heatmapCaption;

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

  /// No description provided for @heatmapDay.
  ///
  /// In en, this message translates to:
  /// **'{date}, {done} of {planned} complete'**
  String heatmapDay(String date, int done, int planned);

  /// No description provided for @heatmapSummary.
  ///
  /// In en, this message translates to:
  /// **'{date} · {done}/{planned} completed'**
  String heatmapSummary(String date, int done, int planned);
}

class _AnalyticsLocalizationsDelegate
    extends LocalizationsDelegate<AnalyticsLocalizations> {
  const _AnalyticsLocalizationsDelegate();

  @override
  Future<AnalyticsLocalizations> load(Locale locale) {
    return SynchronousFuture<AnalyticsLocalizations>(
      lookupAnalyticsLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AnalyticsLocalizationsDelegate old) => false;
}

AnalyticsLocalizations lookupAnalyticsLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AnalyticsLocalizationsEn();
  }

  throw FlutterError(
    'AnalyticsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
