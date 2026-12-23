import 'package:flutter/widgets.dart';

/// The window widths at which the layout changes.
enum Breakpoint {
  /// Headings grow and rows gain detail.
  sm(640),

  /// The icon rail replaces the bottom bar.
  md(768),

  /// The full sidebar replaces the icon rail.
  lg(1024),

  /// The widest layout.
  xl(1280);

  new(this.minWidth);

  final double minWidth;
}

extension BreakpointContext on BuildContext {
  /// Whether the window is at least as wide as [breakpoint].
  bool isAtLeast(Breakpoint breakpoint) =>
      MediaQuery.widthOf(this) >= breakpoint.minWidth;
}
