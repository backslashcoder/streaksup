import 'package:flutter/widgets.dart';

/// Corner radii. See `docs/design_system.md` §4.
abstract final class AppRadii {
  /// Chips and small badges.
  static const sm = BorderRadius.all(Radius.circular(8));

  /// Buttons and inputs.
  static const md = BorderRadius.all(Radius.circular(12));

  /// Cards and tiles.
  static const lg = BorderRadius.all(Radius.circular(16));

  /// Dialogs and hero cards.
  static const xl = BorderRadius.all(Radius.circular(24));

  /// Bottom sheets.
  static const sheet = BorderRadius.vertical(top: Radius.circular(24));

  static const pill = BorderRadius.all(Radius.circular(999));
}
