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
  if (goldenFileComparator case final LocalFileComparator comparator) {
    goldenFileComparator = _TolerantComparator(
      comparator.basedir.resolve('golden_test.dart'),
    );
  }
  await testMain();
}

/// Accepts the slight differences in text smoothing between Windows, where
/// the goldens are made, and Linux, where CI checks them.
class _TolerantComparator extends LocalFileComparator {
  new(super.testFile);

  /// The share of pixels that may differ.
  static const _tolerance = 0.005;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= _tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
