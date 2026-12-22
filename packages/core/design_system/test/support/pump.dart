import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shows [child] on a themed page.
Future<void> pumpComponent(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
  double textScale = 1,
  bool reduceMotion = false,
  TextDirection textDirection = TextDirection.ltr,
}) => tester.pumpWidget(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
      ),
      child: Directionality(textDirection: textDirection, child: app!),
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    ),
  ),
);
