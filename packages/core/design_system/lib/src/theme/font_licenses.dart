import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the licences of the bundled fonts to the app's licence page.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final name in const ['Inter', 'Manrope']) {
      final text = await rootBundle.loadString(
        'packages/design_system/assets/fonts/$name-OFL.txt',
      );
      yield LicenseEntryWithLineBreaks([name], text);
    }
  });
}
