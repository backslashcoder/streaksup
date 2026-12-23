import 'dart:math' as math;

import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Text laid out as a browser lays it out. Use it for every style that has
/// letter spacing or a line height with a fraction.
///
/// Flutter differs from CSS in three ways, which add up over a page: it rounds
/// each line to whole pixels, it puts half of the letter spacing before each
/// letter instead of all of it after, and it breaks words that do not fit.
class AppText extends StatelessWidget {
  const new(
    this.text, {
    required this.style,
    this.textAlign,
    this.isHeader = false,
    super.key,
  }) : span = null;

  const new rich(InlineSpan this.span, {required this.style, super.key})
    : text = null,
      textAlign = null,
      isHeader = false;

  final String? text;
  final InlineSpan? span;
  final TextStyle style;
  final TextAlign? textAlign;

  /// Whether screen readers treat it as a heading.
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    final fontSize = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    final lineHeight = fontSize * style.height!;
    return Semantics(
      header: isHeader ? true : null,
      child: _BrowserLines(
        lineHeight: lineHeight,
        baseline: AppTypography.browserBaseline(style, fontSize, lineHeight),
        shift: -(style.letterSpacing ?? 0) / 2,
        child: Text.rich(
          span ?? TextSpan(text: text),
          style: style,
          textAlign: textAlign,
        ),
      ),
    );
  }
}

class _BrowserLines extends SingleChildRenderObjectWidget {
  const new({
    required this.lineHeight,
    required this.baseline,
    required this.shift,
    super.child,
  });

  final double lineHeight;
  final double baseline;
  final double shift;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBrowserLines(lineHeight, baseline, shift);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderBrowserLines renderObject,
  ) => renderObject.update(lineHeight, baseline, shift);
}

class _RenderBrowserLines extends RenderShiftedBox {
  new(this._lineHeight, this._baseline, this._shift) : super(null);

  double _lineHeight;
  double _baseline;
  double _shift;

  void update(double lineHeight, double baseline, double shift) {
    if (lineHeight == _lineHeight && baseline == _baseline && shift == _shift) {
      return;
    }
    _lineHeight = lineHeight;
    _baseline = baseline;
    _shift = shift;
    markNeedsLayout();
  }

  /// Leaves room for the longest word: a browser lets it stick out rather than
  /// break it.
  double _wide(double width) =>
      math.max(width, child!.getMinIntrinsicWidth(double.infinity));

  BoxConstraints _forChild(BoxConstraints constraints) => BoxConstraints(
    minWidth: constraints.minWidth,
    maxWidth: _wide(constraints.maxWidth),
  );

  /// The height of as many lines as fit in [childHeight].
  double _exact(double childHeight) =>
      (childHeight / _lineHeight).round() * _lineHeight;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _exact(super.computeMinIntrinsicHeight(_wide(width)));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _exact(super.computeMaxIntrinsicHeight(_wide(width)));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child!.getDryLayout(_forChild(constraints));
    return constraints.constrain(Size(size.width, _exact(size.height)));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _baseline;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => _baseline;

  @override
  void performLayout() {
    final child = this.child!
      ..layout(_forChild(constraints), parentUsesSize: true);
    size = constraints.constrain(
      Size(child.size.width, _exact(child.size.height)),
    );
    final own = child.getDistanceToBaseline(TextBaseline.alphabetic)!;
    (child.parentData! as BoxParentData).offset = Offset(
      _shift,
      _baseline - own,
    );
  }
}
