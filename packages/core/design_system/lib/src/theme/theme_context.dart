import 'package:design_system/src/tokens/app_colors.dart';
import 'package:flutter/material.dart';

extension ThemeContext on BuildContext {
  /// The colour tokens of the current theme.
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  /// [duration], or zero if the user asked for reduced motion.
  Duration motion(Duration duration) =>
      MediaQuery.disableAnimationsOf(this) ? Duration.zero : duration;
}
