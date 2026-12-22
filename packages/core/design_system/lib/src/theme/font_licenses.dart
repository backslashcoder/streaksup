import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the licences of the bundled fonts to the app's licence page.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in const [
      ('Inter', 'Inter-OFL.txt'),
      ('Plus Jakarta Sans', 'PlusJakartaSans-OFL.txt'),
      ('Phosphor Icons', 'Phosphor-LICENSE.txt'),
    ]) {
      final text = await rootBundle.loadString(
        'packages/design_system/assets/fonts/$file',
      );
      yield LicenseEntryWithLineBreaks([name], text);
    }
  });
}
