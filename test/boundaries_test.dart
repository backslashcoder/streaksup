import 'dart:io';

import 'package:test/test.dart';

import '../tool/boundaries.dart';

void main() {
  List<String> check(String package, String path, String uri) =>
      importViolations(package: package, path: path, source: "import '$uri';");

  test('the workspace follows its own rules', () {
    expect(checkWorkspace(Directory.current), isEmpty);
  });

  test('the allowed graph has no cycles', () {
    void visit(String package, List<String> trail) {
      expect(trail, isNot(contains(package)), reason: '$trail -> $package');
      for (final dependency in allowedDependencies[package]!) {
        visit(dependency, [...trail, package]);
      }
    }

    for (final package in allowedDependencies.keys) {
      visit(package, []);
    }
  });

  test('allows the imports the architecture intends', () {
    const domain = 'lib/src/domain/entities/streak.dart';
    const data = 'lib/src/data/repositories/repository.dart';
    const page = 'lib/src/presentation/pages/page.dart';
    expect(check('tracking', domain, 'package:habits/habits.dart'), isEmpty);
    expect(
      check('tracking', data, 'package:tracking/src/domain/entities/a.dart'),
      isEmpty,
    );
    expect(
      check('tracking', data, 'package:supabase_client/supabase_client.dart'),
      isEmpty,
    );
    expect(check('tracking', page, 'package:flutter/material.dart'), isEmpty);
    expect(
      check(
        'streaksup_app',
        'lib/app/router/app_router.dart',
        'package:go_router/go_router.dart',
      ),
      isEmpty,
    );
  });

  test('rejects everything the architecture forbids', () {
    const domain = 'lib/src/domain/entities/a.dart';
    const data = 'lib/src/data/repositories/a.dart';
    const page = 'lib/src/presentation/pages/a.dart';
    for (final (package, path, uri) in [
      // Another package's internals, from lib and from tests.
      ('tracking', page, 'package:habits/src/domain/habit.dart'),
      ('tracking', 'test/a_test.dart', 'package:habits/src/a.dart'),
      // Dependencies outside the graph.
      ('habits', domain, 'package:tracking/tracking.dart'),
      ('habits', data, 'package:auth/auth.dart'),
      ('habits', data, 'package:notifications/notifications.dart'),
      ('design_system', 'lib/src/a.dart', 'package:habits/habits.dart'),
      // Restricted external packages.
      ('habits', page, 'package:go_router/go_router.dart'),
      ('habits', data, 'package:supabase_flutter/supabase_flutter.dart'),
      ('streaksup_app', 'lib/a.dart', 'package:get_it/get_it.dart'),
      ('app_core', 'lib/src/a.dart', 'package:flutter/foundation.dart'),
      // Layers.
      ('habits', domain, 'package:flutter/material.dart'),
      ('habits', domain, 'package:supabase_client/supabase_client.dart'),
      ('habits', domain, 'dart:ui'),
      ('habits', domain, 'package:habits/src/data/models/a.dart'),
      ('habits', page, 'package:habits/src/data/models/a.dart'),
      ('habits', page, '../../data/models/a.dart'),
      ('habits', page, 'package:supabase_client/supabase_client.dart'),
      ('habits', data, 'package:habits/src/presentation/pages/a.dart'),
    ]) {
      expect(check(package, path, uri), isNotEmpty, reason: '$package: $uri');
    }
  });

  test('checks exports and every directive in a file', () {
    final violations = importViolations(
      package: 'habits',
      path: 'lib/habits.dart',
      source: '''
import 'dart:async';
export 'package:tracking/tracking.dart' show Completion;
import "package:auth/auth.dart";
''',
    );
    expect(violations, hasLength(2));
  });
}
