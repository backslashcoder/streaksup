// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'profile_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ProfileLocalizationsEn extends ProfileLocalizations {
  ProfileLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Profile & Settings';

  @override
  String get subtitle => 'Make StreaksUp feel like yours.';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get profileCaption => 'Personalize how you appear in this demo.';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get saveProfile => 'Save profile';

  @override
  String get profileSaved => 'Profile updated for this session.';

  @override
  String get profileInvalid => 'Enter your name and a valid email address.';

  @override
  String get preferences => 'Preferences';

  @override
  String get preferencesCaption => 'Choose your look and reminder settings.';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get inAppReminders => 'In-app reminders';

  @override
  String get inAppRemindersCaption =>
      'Show upcoming habit times here. No push or email is sent.';

  @override
  String get explore => 'Explore StreaksUp';

  @override
  String get exploreCaption => 'See your goals and milestones.';

  @override
  String get challenges => 'Challenges';

  @override
  String get achievements => 'Achievements';

  @override
  String get account => 'Account & privacy';

  @override
  String get accountCaption =>
      'This prototype doesn’t store data after a reload.';

  @override
  String get privacy => 'Privacy and demo data';

  @override
  String get privacyBody =>
      'Changes stay in this browser tab until it reloads. Sign-in and password forms are previews and do not send credentials.';

  @override
  String get previewSignIn => 'Preview sign in';

  @override
  String get logOut => 'Log out of demo';
}
