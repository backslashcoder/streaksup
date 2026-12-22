import 'dart:math';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The WCAG 2.1 contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  for (final (name, c) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    test('$name text colours meet WCAG AA', () {
      final pairs = {
        'textPrimary on background': (c.textPrimary, c.background),
        'textPrimary on surface': (c.textPrimary, c.surface),
        'textPrimary on surfaceElevated': (c.textPrimary, c.surfaceElevated),
        'textPrimary on surfaceSunken': (c.textPrimary, c.surfaceSunken),
        'textSecondary on background': (c.textSecondary, c.background),
        'textSecondary on surface': (c.textSecondary, c.surface),
        'textSecondary on surfaceSunken': (c.textSecondary, c.surfaceSunken),
        'primary on surface': (c.primary, c.surface),
        'onPrimary on primary': (c.onPrimary, c.primary),
        'onPrimaryContainer': (c.onPrimaryContainer, c.primaryContainer),
        'onSecondary on secondary': (c.onSecondary, c.secondary),
        'onAccent on accent': (c.onAccent, c.accent),
        'success on surface': (c.success, c.surface),
        'warning on surface': (c.warning, c.surface),
        'error on surface': (c.error, c.surface),
        'onError on error': (c.onError, c.error),
      };
      for (final MapEntry(:key, value: (text, background)) in pairs.entries) {
        expect(
          contrast(text, background),
          greaterThanOrEqualTo(4.5),
          reason: key,
        );
      }
    });
  }

  test('lerp reaches both ends', () {
    final start = AppColors.light.lerp(AppColors.dark, 0);
    final end = AppColors.light.lerp(AppColors.dark, 1);
    expect(start.background, AppColors.light.background);
    expect(end.background, AppColors.dark.background);
  });
}
