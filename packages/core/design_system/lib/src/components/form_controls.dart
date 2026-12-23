import 'package:design_system/src/foundation/box.dart';
import 'package:design_system/src/foundation/pixel_snap.dart';
import 'package:design_system/src/foundation/tappable.dart';
import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_shadows.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';

const _radius = BorderRadius.all(Radius.circular(12));

/// A form control with its label above. The control takes on the weight of
/// the label, as in the reference.
class Field extends StatelessWidget {
  const new({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => DefaultTextStyle(
    style: AppTypography.semibold.copyWith(color: context.colors.ink),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ExcludeSemantics(child: Text(label)),
        Semantics(label: label, child: child),
      ],
    ),
  );
}

/// A text input. [lines] above one makes it a text area that can be resized.
class AppTextField extends StatefulWidget {
  const new({
    this.controller,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.maxLength,
    this.lines = 1,
    this.obscure = false,
    this.keyboardType,
    this.autofillHints,
    this.bordered = true,
    super.key,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? maxLength;
  final int lines;
  final bool obscure;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;

  /// Whether to draw the box. False if the parent draws one.
  final bool bordered;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _focus = FocusNode();
  double _extraHeight = 0;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppTypography.body.copyWith(
      color: colors.ink,
      fontWeight: DefaultTextStyle.of(context).style.fontWeight,
    );
    final area = widget.lines > 1;
    final field = TextField(
      controller: widget.controller,
      focusNode: _focus,
      style: style,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      maxLength: widget.maxLength,
      maxLines: area ? null : 1,
      expands: area,
      textAlignVertical: area ? TextAlignVertical.top : null,
      obscureText: widget.obscure,
      keyboardType: widget.keyboardType,
      autofillHints: widget.autofillHints,
      cursorWidth: 1,
      cursorHeight: 17,
      decoration: InputDecoration(
        isDense: true,
        border: InputBorder.none,
        // The limit applies without a counter.
        counterText: '',
        hintText: widget.placeholder,
        hintStyle: style.copyWith(color: colors.ink.withValues(alpha: .5)),
        contentPadding: widget.bordered
            ? EdgeInsets.symmetric(horizontal: 12, vertical: area ? 8 : 11)
            : const EdgeInsets.symmetric(vertical: 12),
      ),
    );
    if (!widget.bordered) return field;
    final box = Box(
      color: colors.panel,
      border: BorderSide(color: _focus.hasFocus ? colors.accent : colors.line),
      radius: _radius,
      height: area ? widget.lines * 20 + 18 + _extraHeight : null,
      child: field,
    );
    final ring = CustomPaint(
      foregroundPainter: _focus.hasFocus ? ControlFocusRing(colors.ink) : null,
      child: box,
    );
    if (!area) return ring;
    return Stack(
      children: [
        ring,
        PositionedDirectional(
          end: 1,
          bottom: 1,
          child: MouseRegion(
            cursor: SystemMouseCursors.resizeUpDown,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: (details) => setState(
                () => _extraHeight = (_extraHeight + details.delta.dy).clamp(
                  0,
                  400,
                ),
              ),
              child: CustomPaint(
                size: const Size.square(15),
                painter: _GripPainter(colors.ink.withValues(alpha: .75)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The focus outline of a control.
class ControlFocusRing extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    _radius.toRRect(Offset.zero & size).inflate(3),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );

  @override
  bool shouldRepaint(ControlFocusRing oldDelegate) =>
      oldDelegate.color != color;
}

class _GripPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    canvas
      ..drawLine(const Offset(6, 11.5), const Offset(13, 4.5), paint)
      ..drawLine(const Offset(10, 11.5), const Offset(13, 8.5), paint);
  }

  @override
  bool shouldRepaint(_GripPainter oldDelegate) => oldDelegate.color != color;
}

/// The box of a control that opens something: a menu or a picker.
class ControlButton extends StatelessWidget {
  const new({
    required this.onTap,
    required this.child,
    this.label,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    super.key,
  });

  final VoidCallback onTap;
  final Widget child;
  final String? label;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    label: label,
    builder: (context, _) => Box(
      color: context.colors.panel,
      border: BorderSide(color: context.colors.line),
      radius: _radius,
      minHeight: 44,
      padding: padding,
      child: child,
    ),
  );
}

/// A choice from a list, drawn like the browser's own select.
class AppSelect<T> extends StatefulWidget {
  const new({
    required this.values,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    this.label,
    super.key,
  });

  final List<T> values;
  final T value;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  /// Names the control for screen readers if no [Field] does.
  final String? label;

  @override
  State<AppSelect<T>> createState() => _AppSelectState<T>();
}

class _AppSelectState<T> extends State<AppSelect<T>> {
  final _menu = MenuController();
  double _width = 0;

  void _toggle() {
    if (_menu.isOpen) return _menu.close();
    setState(() => _width = context.size!.width);
    _menu.open();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppTypography.body.copyWith(
      color: colors.ink,
      fontWeight: DefaultTextStyle.of(context).style.fontWeight,
    );
    final selected = widget.labelOf(widget.value);
    return MenuAnchor(
      controller: _menu,
      alignmentOffset: const Offset(0, 4),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.panel),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: const WidgetStatePropertyAll(Color(0x66000000)),
        elevation: const WidgetStatePropertyAll(6),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(4)),
        side: WidgetStatePropertyAll(BorderSide(color: colors.line)),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: _radius),
        ),
      ),
      menuChildren: [
        for (final value in widget.values)
          MenuItemButton(
            onPressed: () => widget.onChanged(value),
            style: ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size(_width - 10, 40)),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 12),
              ),
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) =>
                    value == widget.value ||
                        states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.focused)
                    ? colors.soft
                    : colors.panel,
              ),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              foregroundColor: WidgetStatePropertyAll(
                value == widget.value ? colors.accent : colors.ink,
              ),
              textStyle: WidgetStatePropertyAll(style),
              shape: const WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
              ),
            ),
            child: Text(widget.labelOf(value)),
          ),
      ],
      child: ControlButton(
        onTap: _toggle,
        label: [?widget.label, selected].join(', '),
        padding: const EdgeInsets.only(left: 16, right: 4),
        child: Row(
          children: [
            Expanded(
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  // As wide as the widest option.
                  for (final value in widget.values)
                    Visibility.maintain(
                      visible: value == widget.value,
                      child: Text(
                        widget.labelOf(value),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: style,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            CustomPaint(
              size: const Size(13, 10),
              painter: _ChevronPainter(colors.ink),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(5, 3)
      ..lineTo(9, 7)
      ..lineTo(13, 3),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) => oldDelegate.color != color;
}

/// A check box, drawn like the browser's own.
class AppCheckbox extends StatelessWidget {
  const new({required this.value, super.key});

  final bool value;

  @override
  Widget build(BuildContext context) => PixelSnap(
    child: CustomPaint(
      size: const Size.square(20),
      painter: _CheckPainter(checked: value),
    ),
  );
}

class _CheckPainter extends CustomPainter {
  const new({required this.checked});

  final bool checked;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(2),
    );
    if (!checked) {
      canvas
        ..drawRRect(box, Paint()..color = const Color(0xFFFFFFFF))
        ..drawRRect(
          box.deflate(.5),
          Paint()
            ..color = const Color(0xFF767676)
            ..style = PaintingStyle.stroke,
        );
      return;
    }
    canvas
      ..drawRRect(box, Paint()..color = AppPalette.checkbox)
      ..drawPath(
        Path()
          ..moveTo(3.7, 10.4)
          ..lineTo(8, 14.4)
          ..lineTo(16.2, 4.2),
        Paint()
          ..color = AppPalette.onBrand
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.9,
      );
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) =>
      oldDelegate.checked != checked;
}

/// A line that shows or hides its [child] when tapped.
class Disclosure extends StatefulWidget {
  const new({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  State<Disclosure> createState() => _DisclosureState();
}

class _DisclosureState extends State<Disclosure> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Box(
      border: BorderSide(color: colors.line),
      sides: const {AxisDirection.down},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: _open,
            child: Tappable(
              radius: 0,
              onTap: () => setState(() => _open = !_open),
              builder: (context, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    CustomPaint(
                      size: const Size(15, 20),
                      painter: _TrianglePainter(colors.ink, open: _open),
                    ),
                    Expanded(
                      child: Text(
                        widget.title,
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
          if (_open) widget.child,
        ],
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  const new(this.color, {required this.open});

  final Color color;
  final bool open;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()..addPolygon(
      open
          ? const [Offset(0, 6), Offset(9, 6), Offset(4.5, 14)]
          : const [Offset(0, 5.5), Offset(8, 10), Offset(0, 14.5)],
      true,
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_TrianglePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.open != open;
}

/// The native calendar and clock glyphs of the date and time controls.
enum PickerGlyph { calendar, clock }

/// A control that shows a date or a time and opens a picker.
class PickerControl extends StatelessWidget {
  const new({
    required this.text,
    required this.glyph,
    required this.onTap,
    this.onClear,
    this.clearLabel,
    this.label,
    super.key,
  });

  final String text;
  final PickerGlyph glyph;
  final VoidCallback onTap;

  /// Shows a button that clears the value, if there is one to clear.
  final VoidCallback? onClear;
  final String? clearLabel;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final separator = text.contains(':') ? ':' : '-';
    final ink = context.colors.ink;
    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        ControlButton(
          onTap: onTap,
          label: [?label, text].join(', '),
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      // The browser leaves a gap around the separators.
                      for (final (index, char) in text.characters.indexed)
                        TextSpan(
                          text: char,
                          style:
                              char == separator ||
                                  text.startsWith(separator, index + 1)
                              ? const TextStyle(letterSpacing: 1)
                              : null,
                        ),
                    ],
                  ),
                  maxLines: 1,
                  style: AppTypography.semibold.copyWith(color: ink),
                ),
              ),
              CustomPaint(
                size: const Size.square(16),
                painter: _GlyphPainter(glyph, ink),
              ),
            ],
          ),
        ),
        if (onClear case final onClear?)
          PositionedDirectional(
            end: 34,
            child: Tappable(
              onTap: onClear,
              label: clearLabel,
              radius: 6,
              builder: (context, _) => SizedBox.square(
                dimension: 28,
                child: Center(
                  child: AppIcon(
                    AppIcons.close,
                    size: 14,
                    color: context.colors.muted,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const new(this.glyph, this.color);

  final PickerGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    switch (glyph) {
      case PickerGlyph.calendar:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(2.65, 2.65, 13.35, 13.35, const Radius.circular(1)),
            stroke,
          )
          ..drawRect(const Rect.fromLTRB(2.5, 2.5, 13.5, 5.6), fill)
          ..drawRect(const Rect.fromLTRB(4, 1.3, 5.3, 3), fill)
          ..drawRect(const Rect.fromLTRB(10.7, 1.3, 12, 3), fill);
      case PickerGlyph.clock:
        canvas
          ..drawCircle(const Offset(6, 7), 5.4, stroke)
          ..drawPath(
            Path()
              ..moveTo(5.9, 4)
              ..lineTo(5.9, 7.2)
              ..lineTo(8.4, 8.7),
            stroke..strokeWidth = 1.1,
          );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}

/// The buttons that switch between views, on a soft track.
class SegmentedToggle<T> extends StatelessWidget {
  const new({
    required this.values,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    super.key,
  });

  final List<T> values;
  final T value;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Box(
      color: colors.soft,
      radius: _radius,
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in values)
            Tappable(
              onTap: () => onChanged(item),
              selected: item == value,
              focusColor: colors.accent,
              builder: (context, states) => Box(
                color: states.hovered
                    ? colors.soft
                    : item == value
                    ? colors.panel
                    : null,
                radius: _radius,
                shadows: item == value ? AppShadows.small : null,
                minHeight: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    labelOf(item),
                    style: AppTypography.semibold.copyWith(
                      color: colors.accent,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
