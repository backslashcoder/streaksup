import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// Shows one of [children] and keeps the others alive but hidden. A newly
/// selected child fades in while it grows a little.
class FadeThroughTabs extends StatefulWidget {
  const new({required this.index, required this.children, super.key});

  final int index;
  final List<Widget> children;

  @override
  State<FadeThroughTabs> createState() => _FadeThroughTabsState();
}

class _FadeThroughTabsState extends State<FadeThroughTabs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );
  late final Animation<double> _entrance = _controller.drive(
    CurveTween(curve: AppMotion.enter),
  );
  late final Animation<double> _growth = _entrance.drive(
    Tween(begin: 0.98, end: 1),
  );

  @override
  void didUpdateWidget(FadeThroughTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _controller
        ..duration = context.motion.crossfade
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = context.motion.isReduced;
    return FadeTransition(
      opacity: _entrance,
      child: ScaleTransition(
        scale: still ? kAlwaysCompleteAnimation : _growth,
        child: IndexedStack(
          index: widget.index,
          children: [
            for (final (index, child) in widget.children.indexed)
              TickerMode(enabled: index == widget.index, child: child),
          ],
        ),
      ),
    );
  }
}
