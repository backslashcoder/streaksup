import 'package:flutter/material.dart';

/// A rounded border around a filled input whose label sits inside.
///
/// [OutlineInputBorder] would cut a gap for the label and lift it onto the
/// line.
class FilledInputBorder extends OutlineInputBorder {
  const new({super.borderSide, super.borderRadius});

  new _lerp(FilledInputBorder a, FilledInputBorder b, double t)
    : this(
        borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
        borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
      );

  @override
  bool get isOutline => false;

  @override
  FilledInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => FilledInputBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  FilledInputBorder scale(double t) => FilledInputBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is FilledInputBorder
      ? FilledInputBorder._lerp(a, this, t)
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is FilledInputBorder
      ? FilledInputBorder._lerp(this, b, t)
      : super.lerpTo(b, t);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);
}
