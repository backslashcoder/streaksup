import 'package:design_system/design_system.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
}

void main() {
  /// WCAG AA for body text.
  void expectReadable(String name, Color text, Color background) => test(
    name,
    () => expect(_contrast(text, background), greaterThanOrEqualTo(4.5)),
  );

  for (final (theme, colors) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    group(theme, () {
      for (final (name, surface) in [
        ('paper', colors.paper),
        ('panel', colors.panel),
        ('soft', colors.soft),
      ]) {
        expectReadable('ink on $name', colors.ink, surface);
        expectReadable('muted on $name', colors.muted, surface);
        expectReadable('accent on $name', colors.accent, surface);
      }
    });
  }

  for (final tone in AppTone.values) {
    expectReadable('${tone.name} tile', tone.foreground, tone.background);
  }
  expectReadable('button', AppPalette.onBrand, AppPalette.brand);
  expectReadable('hero', AppPalette.heroText, AppPalette.heroEnd);
  expectReadable('avatar', AppPalette.onAvatar, AppPalette.avatar);
  expectReadable('low heat', AppPalette.onHeatLow, AppPalette.heatLow);
  expectReadable('medium heat', AppPalette.onHeatMedium, AppPalette.heatMedium);
}
