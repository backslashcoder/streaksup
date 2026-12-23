import 'package:flutter/painting.dart';

/// The shadows of the design reference.
abstract final class AppShadows {
  static final List<BoxShadow> panel = [
    _css(const Color(0x0427133A), y: 2, blur: 4),
  ];
  static final List<BoxShadow> small = [
    _css(_black10, y: 1, blur: 3),
    _css(_black10, y: 1, blur: 2, spread: -1),
  ];
  static final List<BoxShadow> large = [
    _css(_black10, y: 10, blur: 15, spread: -3),
    _css(_black10, y: 4, blur: 6, spread: -4),
  ];
  static final List<BoxShadow> extraLarge = [
    _css(_black10, y: 20, blur: 25, spread: -5),
    _css(_black10, y: 8, blur: 10, spread: -6),
  ];
  static final List<BoxShadow> button = [
    _css(const Color(0x346037B6), y: 3, blur: 7),
  ];

  static const _black10 = Color(0x1A000000);

  /// A CSS shadow. CSS blurs with a sigma of half the blur radius; Flutter
  /// uses `radius * 0.57735 + 0.5`.
  static BoxShadow _css(
    Color color, {
    required double y,
    required double blur,
    double spread = 0,
  }) => BoxShadow(
    color: color,
    offset: Offset(0, y),
    blurRadius: (blur / 2 - 0.5) / 0.57735,
    spreadRadius: spread,
  );
}
