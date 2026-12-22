import 'package:design_system/src/theme/theme_context.dart';
import 'package:flutter/widgets.dart';

/// Elevation levels. In the dark theme the shadows are transparent, and
/// lighter surfaces show elevation instead.
enum AppElevation {
  /// Cards.
  e1([(1, 2, 0.06), (2, 8, 0.04)]),

  /// Raised elements, such as the navigation bar.
  e2([(6, 20, 0.08)]),

  /// Dialogs and sheets.
  e3([(16, 40, 0.12)]);

  new(this._layers);

  /// The vertical offset, blur and opacity of each shadow.
  final List<(double, double, double)> _layers;

  List<BoxShadow> shadows(BuildContext context) {
    final color = context.colors.shadow;
    return [
      for (final (dy, blur, opacity) in _layers)
        BoxShadow(
          color: color.withValues(alpha: color.a * opacity),
          offset: Offset(0, dy),
          blurRadius: blur,
        ),
    ];
  }
}
