import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/contrast.dart';

void main() {
  for (final color in HabitColor.values) {
    test('${color.name} stays readable in both themes', () {
      for (final (swatch, surface) in [
        (color.light, AppColors.light.surface),
        (color.dark, AppColors.dark.surface),
      ]) {
        expect(
          contrast(swatch.onContainer, swatch.container),
          greaterThanOrEqualTo(4.5),
        );
        // WCAG asks for 3:1 for graphics.
        expect(contrast(swatch.onBase, swatch.base), greaterThanOrEqualTo(3));
        expect(contrast(swatch.base, surface), greaterThanOrEqualTo(3));
      }
    });
  }

  test('keys round-trip and unknown keys fall back', () {
    for (final color in HabitColor.values) {
      expect(HabitColor.fromKey(color.name), color);
    }
    for (final icon in HabitIcon.values) {
      expect(HabitIcon.fromKey(icon.name), icon);
    }
    expect(HabitColor.fromKey('from-the-future'), HabitColor.slate);
    expect(HabitIcon.fromKey('from-the-future'), HabitIcon.star);
  });

  test('no two habit icons look the same', () {
    final glyphs = {for (final icon in HabitIcon.values) icon.data.codePoint};
    expect(glyphs, hasLength(HabitIcon.values.length));
  });
}
