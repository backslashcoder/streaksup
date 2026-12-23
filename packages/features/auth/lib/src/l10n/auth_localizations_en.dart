// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AuthLocalizationsEn extends AuthLocalizations {
  AuthLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Sign in';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get headline => 'Small habits.\nBigger days.';

  @override
  String get pitch =>
      'Build routines that feel good today, and make a difference tomorrow.';

  @override
  String get motto => 'A little better, one day at a time.';

  @override
  String get back => 'Back to StreaksUp';

  @override
  String get previewNote =>
      'Preview the account experience. No account is created or changed.';

  @override
  String get fullName => 'Full name';

  @override
  String get email => 'Email';

  @override
  String get emailPlaceholder => 'you@example.com';

  @override
  String get password => 'Password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordPlaceholder => 'At least 8 characters';

  @override
  String get continueToReset => 'Continue to reset';

  @override
  String get createAccount => 'Create an account';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get resetOpened =>
      'This demo opens the reset form directly. No email was sent.';

  @override
  String get resetDone =>
      'Reset flow complete. No account credentials were changed.';

  @override
  String get nameRequired => 'Enter your name.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordShort => 'Use at least 8 characters.';
}
