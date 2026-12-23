import 'package:flutter/widgets.dart';

/// Rows of cells whose widths are in the proportions of [columns].
class ResponsiveGrid extends StatelessWidget {
  const new({
    required this.columns,
    required this.children,
    required this.gap,
    this.stretch = true,
    super.key,
  });

  /// For example `[1.9, 1]`. The cells fill one row after the other.
  final List<double> columns;

  final List<Widget> children;
  final double gap;

  /// Whether the cells of a row are all as tall as the tallest.
  final bool stretch;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: gap,
    children: [
      for (var start = 0; start < children.length; start += columns.length)
        _row(start),
    ],
  );

  Widget _row(int start) {
    if (columns.length == 1) return children[start];
    final row = Row(
      crossAxisAlignment: stretch
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      spacing: gap,
      children: [
        for (final (i, flex) in columns.indexed)
          Expanded(
            // Flex factors are whole numbers.
            flex: (flex * 1000).round(),
            child: start + i < children.length
                ? children[start + i]
                : const SizedBox.shrink(),
          ),
      ],
    );
    return stretch ? IntrinsicHeight(child: row) : row;
  }
}
