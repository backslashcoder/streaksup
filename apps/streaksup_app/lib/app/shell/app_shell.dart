import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:streaksup_app/app/shell/bottom_bar.dart';
import 'package:streaksup_app/app/shell/destinations.dart';
import 'package:streaksup_app/app/shell/sidebar.dart';

/// The navigation around every page: a sidebar, an icon rail on a tablet, or
/// a bottom bar on a phone.
class AppShell extends StatelessWidget {
  const new({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final current = Destination.of(location);
    final colors = context.colors;
    // The route's barrier hides everything before it from screen readers.
    // The container keeps that inside the page.
    final page = Semantics(
      container: true,
      explicitChildNodes: true,
      child: child,
    );
    return Material(
      color: colors.paper,
      textStyle: AppTypography.body.copyWith(color: colors.ink),
      child: context.isAtLeast(Breakpoint.md)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Sidebar(current: current),
                Expanded(child: page),
              ],
            )
          : Stack(
              children: [
                page,
                Align(
                  alignment: Alignment.bottomCenter,
                  child: BottomBar(current: current),
                ),
              ],
            ),
    );
  }
}
