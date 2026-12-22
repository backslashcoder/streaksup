import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file here. Goldens show the real fonts.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (family, file) in const [
    ('Inter', 'Inter.ttf'),
    ('PlusJakartaSans', 'PlusJakartaSans.ttf'),
    ('PhosphorRegular', 'Phosphor-Regular.ttf'),
    ('PhosphorFill', 'Phosphor-Fill.ttf'),
  ]) {
    final loader = FontLoader('packages/design_system/$family')
      ..addFont(rootBundle.load('packages/design_system/assets/fonts/$file'));
    await loader.load();
  }
  await testMain();
}
