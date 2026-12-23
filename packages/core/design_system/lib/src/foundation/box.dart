import 'dart:math' as math;

import 'package:design_system/src/foundation/pixel_snap.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A decorated box that works like one in CSS.
///
/// The border takes up space inside the box, and the edges land on whole
/// pixels even where the layout has fractions, so that lines stay sharp.
class Box extends StatelessWidget {
  const new({
    this.child,
    this.color,
    this.gradient,
    this.border = BorderSide.none,
    this.sides = const {
      AxisDirection.up,
      AxisDirection.right,
      AxisDirection.down,
      AxisDirection.left,
    },
    this.radius = BorderRadius.zero,
    this.shadows,
    this.padding = EdgeInsets.zero,
    this.width,
    this.height,
    this.minHeight = 0,
    super.key,
  });

  final Widget? child;
  final Color? color;
  final Gradient? gradient;
  final BorderSide border;

  /// The sides that have the [border].
  final Set<AxisDirection> sides;

  final BorderRadius radius;
  final List<BoxShadow>? shadows;
  final EdgeInsets padding;
  final double? width;
  final double? height;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    double width(AxisDirection side) =>
        border.style == BorderStyle.none || !sides.contains(side)
        ? 0
        : border.width;
    final edges = EdgeInsets.fromLTRB(
      width(AxisDirection.left),
      width(AxisDirection.up),
      width(AxisDirection.right),
      width(AxisDirection.down),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: height ?? minHeight,
        maxHeight: height ?? double.infinity,
        minWidth: this.width ?? 0,
        maxWidth: this.width ?? double.infinity,
      ),
      child: _SnappedDecoration(
        decoration: BoxDecoration(
          color: color,
          gradient: gradient,
          borderRadius: radius == BorderRadius.zero ? null : radius,
          boxShadow: shadows,
        ),
        edges: edges,
        edgeColor: border.color,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        child: Padding(padding: padding + edges, child: child),
      ),
    );
  }
}

class _SnappedDecoration extends SingleChildRenderObjectWidget {
  const new({
    required this.decoration,
    required this.edges,
    required this.edgeColor,
    required this.devicePixelRatio,
    super.child,
  });

  final BoxDecoration decoration;
  final EdgeInsets edges;
  final Color edgeColor;
  final double devicePixelRatio;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSnappedDecoration(decoration, edges, edgeColor, devicePixelRatio);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSnappedDecoration renderObject,
  ) => renderObject
    ..decoration = decoration
    ..edges = edges
    ..edgeColor = edgeColor
    ..devicePixelRatio = devicePixelRatio;
}

class _RenderSnappedDecoration extends RenderProxyBox {
  new(this._decoration, this._edges, this._edgeColor, this._devicePixelRatio);

  BoxDecoration _decoration;
  BoxDecoration get decoration => _decoration;
  set decoration(BoxDecoration value) {
    if (value == _decoration) return;
    _decoration = value;
    _painter?.dispose();
    _painter = null;
    markNeedsPaint();
  }

  EdgeInsets _edges;
  EdgeInsets get edges => _edges;
  set edges(EdgeInsets value) {
    if (value == _edges) return;
    _edges = value;
    markNeedsPaint();
  }

  Color _edgeColor;
  Color get edgeColor => _edgeColor;
  set edgeColor(Color value) {
    if (value == _edgeColor) return;
    _edgeColor = value;
    markNeedsPaint();
  }

  double _devicePixelRatio;
  double get devicePixelRatio => _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsPaint();
  }

  BoxPainter? _painter;

  @override
  void paint(PaintingContext context, Offset offset) {
    double snap(double value) => snapToPixel(value, _devicePixelRatio);
    final rect = Rect.fromLTRB(
      snap(offset.dx),
      snap(offset.dy),
      snap(offset.dx + size.width),
      snap(offset.dy + size.height),
    );
    (_painter ??= _decoration.createBoxPainter(
      markNeedsPaint,
    )).paint(context.canvas, rect.topLeft, ImageConfiguration(size: rect.size));
    if (_edges != EdgeInsets.zero) {
      final radius = _decoration.borderRadius as BorderRadius? ?? .zero;
      final outer = radius.toRRect(rect);
      context.canvas
        ..save()
        // Keeps the faint edges of the other corners out.
        ..clipRect(
          Rect.fromLTRB(
            rect.left,
            rect.top,
            rect.right,
            _edges == EdgeInsets.only(top: _edges.top)
                ? rect.top + math.max(_edges.top, radius.topLeft.y)
                : rect.bottom,
          ),
        )
        ..drawDRRect(outer, _deflate(outer), Paint()..color = _edgeColor)
        ..restore();
    }
    super.paint(context, offset);
  }

  /// [outer] without the border. The corners tighten by its width.
  RRect _deflate(RRect outer) {
    Radius corner(Radius radius, double x, double y) =>
        Radius.elliptical(math.max(0, radius.x - x), math.max(0, radius.y - y));
    return RRect.fromRectAndCorners(
      _edges.deflateRect(outer.outerRect),
      topLeft: corner(outer.tlRadius, _edges.left, _edges.top),
      topRight: corner(outer.trRadius, _edges.right, _edges.top),
      bottomLeft: corner(outer.blRadius, _edges.left, _edges.bottom),
      bottomRight: corner(outer.brRadius, _edges.right, _edges.bottom),
    );
  }

  @override
  void dispose() {
    _painter?.dispose();
    super.dispose();
  }
}
