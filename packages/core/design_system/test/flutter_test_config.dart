import 'dart:async';
import 'dart:math';
import 'dart:ui';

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

/// Accepts the differences in edge smoothing between Windows, where the
/// goldens are made, and Linux, where CI checks them.
///
/// Smoothing changes many pixels but hardly the average colour of a small
/// block, while a different icon, letter or colour changes both. So this
/// compares the averages.
class _TolerantComparator extends LocalFileComparator {
  new(super.testFile);

  static const _blockSize = 8;

  /// How far the average of any block may be off, on a scale of 0 to 255.
  static const _tolerance = 8.0;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final goldenBytes = Uint8List.fromList(await getGoldenBytes(golden));
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      goldenBytes,
    );
    if (result.passed) {
      result.dispose();
      return true;
    }
    final difference = await _largestDifference(imageBytes, goldenBytes);
    if (difference <= _tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(
      '$error\nPixel test failed for $golden: a block is off by '
      '${difference.toStringAsFixed(1)}, more than $_tolerance.',
    );
  }

  /// The largest difference between the averages of two matching blocks, or
  /// infinity if the sizes differ.
  static Future<double> _largestDifference(Uint8List a, Uint8List b) async {
    final (widthA, heightA, pixelsA) = await _decode(a);
    final (widthB, heightB, pixelsB) = await _decode(b);
    if (widthA != widthB || heightA != heightB) return double.infinity;

    var largest = 0.0;
    for (var top = 0; top < heightA; top += _blockSize) {
      for (var left = 0; left < widthA; left += _blockSize) {
        final bottom = min(top + _blockSize, heightA);
        final right = min(left + _blockSize, widthA);
        final count = (bottom - top) * (right - left);
        for (var channel = 0; channel < 4; channel++) {
          var sum = 0;
          for (var y = top; y < bottom; y++) {
            for (var x = left; x < right; x++) {
              final i = (y * widthA + x) * 4 + channel;
              sum += pixelsA[i] - pixelsB[i];
            }
          }
          largest = max(largest, sum.abs() / count);
        }
      }
    }
    return largest;
  }

  static Future<(int, int, Uint8List)> _decode(Uint8List png) async {
    final codec = await instantiateImageCodec(png);
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData();
    final decoded = (image.width, image.height, data!.buffer.asUint8List());
    image.dispose();
    codec.dispose();
    return decoded;
  }
}
