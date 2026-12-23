import 'package:design_system/src/foundation/box.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/breakpoint.dart';
import 'package:flutter/material.dart';

/// Opens [builder] as a dialog: the full screen on a phone, a tall card on
/// anything wider.
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showGeneralDialog<T>(
  context: context,
  barrierColor: AppPalette.scrim,
  transitionDuration: Duration.zero,
  pageBuilder: (context, _, _) => _DialogFrame(child: builder(context)),
);

class _DialogFrame extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = context.isAtLeast(Breakpoint.sm);
    final size = MediaQuery.sizeOf(context);
    final radius = BorderRadius.circular(wide ? 22 : 0);
    return Center(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Box(
          width: wide ? 540 : size.width,
          height: wide ? size.height * .92 : size.height,
          color: context.colors.panel,
          radius: radius,
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              type: MaterialType.transparency,
              child: SingleChildScrollView(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
