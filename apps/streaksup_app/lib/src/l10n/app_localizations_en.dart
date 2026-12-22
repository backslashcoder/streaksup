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
}
