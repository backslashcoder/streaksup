import 'package:flutter/material.dart';

/// The shades of one habit colour in one theme.
@immutable
final class HabitSwatch {
  const new({
    required this.base,
    required this.onBase,
    required this.container,
    required this.onContainer,
  });

  /// Filled checks, rings and calendar days.
  final Color base;

  /// Glyphs on [base].
  final Color onBase;

  /// The tinted background behind an icon.
  final Color container;

  /// Icons and text on [container].
  final Color onContainer;
}

/// The colours a habit can have. The [name] is what the database stores, so
/// never rename a value.
enum HabitColor {
  ember(
    light: HabitSwatch(
      base: Color(0xFFD9502A),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFFDE6DC),
      onContainer: Color(0xFF7A2A10),
    ),
    dark: HabitSwatch(
      base: Color(0xFFFF8A5C),
      onBase: Color(0xFF14151C),
      container: Color(0xFF3A1E14),
      onContainer: Color(0xFFFFC9B3),
    ),
  ),
  saffron(
    light: HabitSwatch(
      base: Color(0xFFB4760A),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFFBEBCB),
      onContainer: Color(0xFF6B4500),
    ),
    dark: HabitSwatch(
      base: Color(0xFFF2B84B),
      onBase: Color(0xFF14151C),
      container: Color(0xFF36290F),
      onContainer: Color(0xFFFBDDA0),
    ),
  ),
  sage(
    light: HabitSwatch(
      base: Color(0xFF5A8656),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFE3EEDF),
      onContainer: Color(0xFF2F5230),
    ),
    dark: HabitSwatch(
      base: Color(0xFF9CC795),
      onBase: Color(0xFF14151C),
      container: Color(0xFF22301F),
      onContainer: Color(0xFFCBE5C6),
    ),
  ),
  teal(
    light: HabitSwatch(
      base: Color(0xFF138380),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFD8F0EE),
      onContainer: Color(0xFF0B5250),
    ),
    dark: HabitSwatch(
      base: Color(0xFF4FC9C3),
      onBase: Color(0xFF14151C),
      container: Color(0xFF12312F),
      onContainer: Color(0xFFA5E9E5),
    ),
  ),
  ocean(
    light: HabitSwatch(
      base: Color(0xFF2478C4),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFDCEBFA),
      onContainer: Color(0xFF124A80),
    ),
    dark: HabitSwatch(
      base: Color(0xFF6DB4F5),
      onBase: Color(0xFF14151C),
      container: Color(0xFF152B41),
      onContainer: Color(0xFFBCDDFB),
    ),
  ),
  indigo(
    light: HabitSwatch(
      base: Color(0xFF4B4DC9),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFE4E4FA),
      onContainer: Color(0xFF2F3193),
    ),
    dark: HabitSwatch(
      base: Color(0xFF9C9EFF),
      onBase: Color(0xFF14151C),
      container: Color(0xFF24264D),
      onContainer: Color(0xFFD0D1FF),
    ),
  ),
  violet(
    light: HabitSwatch(
      base: Color(0xFF8048C7),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFEFE3FB),
      onContainer: Color(0xFF57289A),
    ),
    dark: HabitSwatch(
      base: Color(0xFFC39BF5),
      onBase: Color(0xFF14151C),
      container: Color(0xFF32234A),
      onContainer: Color(0xFFE4D0FC),
    ),
  ),
  rose(
    light: HabitSwatch(
      base: Color(0xFFCF3F72),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFFBE0EA),
      onContainer: Color(0xFF8A1F49),
    ),
    dark: HabitSwatch(
      base: Color(0xFFF58AB0),
      onBase: Color(0xFF14151C),
      container: Color(0xFF3F1D2C),
      onContainer: Color(0xFFFCC8DB),
    ),
  ),
  slate(
    light: HabitSwatch(
      base: Color(0xFF5F6780),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFE7E9EF),
      onContainer: Color(0xFF3B4256),
    ),
    dark: HabitSwatch(
      base: Color(0xFFA6AEC4),
      onBase: Color(0xFF14151C),
      container: Color(0xFF282C38),
      onContainer: Color(0xFFD5DAE6),
    ),
  ),
  forest(
    light: HabitSwatch(
      base: Color(0xFF2A7350),
      onBase: Color(0xFFFFFFFF),
      container: Color(0xFFDAEEE3),
      onContainer: Color(0xFF174D34),
    ),
    dark: HabitSwatch(
      base: Color(0xFF5FC593),
      onBase: Color(0xFF14151C),
      container: Color(0xFF163326),
      onContainer: Color(0xFFB0E7CB),
    ),
  );

  new({required this.light, required this.dark});

  /// The colour stored as [key]. An unknown key, such as one written by a
  /// newer version of the app, gives [slate].
  factory fromKey(String key) => values.asNameMap()[key] ?? slate;

  final HabitSwatch light;
  final HabitSwatch dark;

  /// The shades for the current theme.
  HabitSwatch of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}
