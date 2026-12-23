import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the real fonts, so that the layout tests see real text widths.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final family in ['Inter', 'Manrope']) {
    final loader = FontLoader('packages/design_system/$family')
      ..addFont(
        rootBundle.load('packages/design_system/assets/fonts/$family.ttf'),
      );
    await loader.load();
  }
  await testMain();
}
