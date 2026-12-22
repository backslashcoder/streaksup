import 'dart:io';

import 'boundaries.dart';

/// Fails if any package breaks the dependency rules in
/// `docs/architecture.md`. Run it from the workspace root.
void main() {
  final violations = checkWorkspace(Directory.current);
  if (violations.isEmpty) {
    stdout.writeln('Package boundaries OK.');
    return;
  }
  violations.forEach(stderr.writeln);
  stderr.writeln('${violations.length} boundary violation(s).');
  exitCode = 1;
}
