import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Rounds [value] to a whole number of device pixels.
double snapToPixel(double value, double devicePixelRatio) =>
    (value * devicePixelRatio).roundToDouble() / devicePixelRatio;

/// Paints a drawing from a whole pixel on, as browsers do, so that its lines
/// stay sharp where the layout has fractions.
class PixelSnap extends SingleChildRenderObjectWidget {
  const new({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPixelSnap(MediaQuery.devicePixelRatioOf(context));

  @override
  void updateRenderObject(
    BuildContext context,
    // The type is only used by the framework.
    // ignore: library_private_types_in_public_api
    _RenderPixelSnap renderObject,
  ) => renderObject.devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
}

class _RenderPixelSnap extends RenderProxyBox {
  new(this._devicePixelRatio);

  double _devicePixelRatio;
  double get devicePixelRatio => _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) => super.paint(
    context,
    Offset(
      snapToPixel(offset.dx, _devicePixelRatio),
      snapToPixel(offset.dy, _devicePixelRatio),
    ),
  );
}
