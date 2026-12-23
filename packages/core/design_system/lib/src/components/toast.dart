import 'dart:async';

import 'package:design_system/src/foundation/box.dart';
import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_shadows.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:design_system/src/tokens/breakpoint.dart';
import 'package:flutter/material.dart';

/// Shows short messages above [child], one at a time.
class ToastHost extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  static const duration = Duration(milliseconds: 3200);

  @override
  State<ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<ToastHost> {
  Timer? _timer;
  String? _text;

  void _show(String text) {
    _timer?.cancel();
    setState(() => _text = text);
    _timer = Timer(ToastHost.duration, () => setState(() => _text = null));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      children: [
        widget.child,
        if (_text case final text?)
          Positioned(
            left: 16,
            right: 16,
            bottom: context.isAtLeast(Breakpoint.md) ? 20 : 80,
            child: Align(
              alignment: Alignment.centerRight,
              child: Semantics(
                liveRegion: true,
                child: Box(
                  color: colors.panel,
                  border: BorderSide(color: colors.line),
                  radius: BorderRadius.circular(12),
                  shadows: AppShadows.large,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      AppIcon(AppIcons.check, size: 18, color: colors.accent),
                      Flexible(
                        child: Text(
                          text,
                          style: AppTypography.semibold.copyWith(
                            color: colors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Shows [text] in the [ToastHost] around [context].
void showToast(BuildContext context, String text) =>
    context.findAncestorStateOfType<_ToastHostState>()!._show(text);
