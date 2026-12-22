import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Gives the system bars icons that suit the theme, on every page. An
/// `AppBar` would do so only for the pages that have one.
///
/// Pass it as the `builder` of a [MaterialApp].
Widget systemBarsBuilder(BuildContext context, Widget? child) =>
    AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).appBarTheme.systemOverlayStyle!,
      child: child!,
    );
