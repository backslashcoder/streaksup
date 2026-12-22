import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:flutter/material.dart';

extension ThemeContext on BuildContext {
  /// The colour tokens of the current theme.
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  /// The motion tokens, reduced if the user asked for that.
  AppMotion get motion => AppMotion.of(this);
}
