import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (theme, colors, brightness) in [
    (AppTheme.light(), AppColors.light, Brightness.light),
    (AppTheme.dark(), AppColors.dark, Brightness.dark),
  ]) {
    testWidgets('${brightness.name} theme exposes its tokens', (tester) async {
      late AppColors found;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              found = context.colors;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(found, colors);
      expect(theme.brightness, brightness);
      expect(theme.scaffoldBackgroundColor, colors.background);
    });
  }
}
