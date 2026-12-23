// Path data cannot be wrapped.
// ignore_for_file: lines_longer_than_80_chars

import 'package:design_system/src/foundation/pixel_snap.dart';
import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

/// The line icons of the design reference: SVG path data in a 24 x 24 box.
enum AppIcons {
  flame(
    'M12 22c-4.1 0-7-2.7-7-6.7 0-3 1.8-5.6 4-7.2-.1 2.1 1 3.2 1 3.2 1.8-2.7 2.5-5.7 2-9.3 4 2.4 7 7 7 12.4 0 4.3-2.8 7.6-7 7.6Zm0 0c-1.7 0-3-1.3-3-3 0-1.6 1.2-2.8 3-4.5 1.8 1.7 3 2.9 3 4.5 0 1.7-1.3 3-3 3Z',
  ),
  home('m3 10 9-7 9 7v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z M9 21v-7h6v7'),
  habits('M9 5H5v16h14V5h-4 M9 3h6v4H9z M8 13l2 2 5-5 M8 18h8'),
  calendar(
    'M4 6h16a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1Z M8 3v6m8-6v6M3 11h18',
  ),
  chart('M4 4v16h16 M8 16v-4m5 4V8m5 8V5'),
  target(
    'M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0Zm-4 0a6 6 0 1 1-12 0 6 6 0 0 1 12 0Zm-5 0a1 1 0 1 1-2 0 1 1 0 0 1 2 0Z',
  ),
  trophy(
    'M8 4h8v7a4 4 0 0 1-8 0V4Zm0 2H4v2a4 4 0 0 0 4 4m8-6h4v2a4 4 0 0 1-4 4m-4 3v5m-4 0h8',
  ),
  settings(
    'M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8Zm8 4 2 2-2 3-3-.3-1.5.9-.5 3.4h-4l-.6-3.4-1.5-.9-3 .3-2-3 2-2v-1l-2-2 2-3 3 .3 1.5-.9L11 2h4l.5 3.4 1.5.9 3-.3 2 3-2 2Z',
  ),
  user(
    'M16 7a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM4 21v-2a5 5 0 0 1 5-5h6a5 5 0 0 1 5 5v2',
  ),
  bell('M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9m-8 12a2 2 0 0 0 4 0'),
  plus('M12 5v14M5 12h14'),
  right('m9 6 6 6-6 6'),
  left('m15 6-6 6 6 6'),
  down('m6 9 6 6 6-6'),
  arrow('M4 12h15m-6-6 6 6-6 6'),
  check('m5 12 4 4L19 6'),
  close('m6 6 12 12M18 6 6 18'),
  bolt('m13 2-9 12h7l-1 8 10-12h-7z'),
  spark('M12 2c1 6 4 9 10 10-6 1-9 4-10 10-1-6-4-9-10-10 6-1 9-4 10-10Z'),
  sun(
    'M16 12a4 4 0 1 1-8 0 4 4 0 0 1 8 0Zm-4-10v3m0 14v3M2 12h3m14 0h3M5 5l2 2m10 10 2 2m0-14-2 2M7 17l-2 2',
  ),
  book('M12 6C9 3 5 4 3 5v14c3-1 6-1 9 1 3-2 6-2 9-1V5c-2-1-6-2-9 1Zm0 0v14'),
  drop('M12 2c3 4 7 8 7 12a7 7 0 1 1-14 0c0-4 4-8 7-12Z'),
  walk(
    'M15 5a2 2 0 1 1-4 0 2 2 0 0 1 4 0ZM8 21l3-6m5 6-2-5-3-3 1-5m-6 5 2-3 4-2 4 4h3',
  ),
  moon('M20 15a8 8 0 0 1-11-11 9 9 0 1 0 11 11Z'),
  clock('M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0ZM12 6v6l4 2'),
  search('M16 10a6 6 0 1 1-12 0 6 6 0 0 1 12 0Zm-2 4 6 6'),
  lock('M7 10V7a5 5 0 0 1 10 0v3M5 10h14v11H5z'),
  edit('m4 15 11-11a2 2 0 0 1 3 0l2 2a2 2 0 0 1 0 3L9 20l-5 1z M13 6l5 5');

  new(this._data);

  final String _data;

  static final _paths = <AppIcons, Path>{};

  Path get _path => _paths[this] ??= parseSvgPath(_data);
}

/// Turns SVG path data into a [Path].
Path parseSvgPath(String data) {
  final proxy = _PathProxy();
  writeSvgPathDataToPath(data, proxy);
  return proxy.path;
}

class _PathProxy extends PathProxy {
  final Path path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}

/// Draws one of the [AppIcons], in the text colour unless [color] is given.
///
/// It is decoration: put the meaning in the text or label of its parent.
class AppIcon extends StatelessWidget {
  const new(this.icon, {this.size = 20, this.color, super.key});

  final AppIcons icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => PixelSnap(
    child: CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(
        icon,
        color ?? DefaultTextStyle.of(context).style.color!,
      ),
    ),
  );
}

class _IconPainter extends CustomPainter {
  const new(this.icon, this.color);

  final AppIcons icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 24)
    ..drawPath(
      icon._path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

  @override
  bool shouldRepaint(_IconPainter oldDelegate) =>
      oldDelegate.icon != icon || oldDelegate.color != color;
}
