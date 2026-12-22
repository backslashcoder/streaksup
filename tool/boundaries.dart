import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

const _features = {
  'achievements',
  'analytics',
  'auth',
  'challenges',
  'habits',
  'profile',
  'tracking',
};

const _app = 'streaksup_app';

/// The workspace packages that each package may depend on. This is the graph
/// in `docs/architecture.md` §5; change both together.
const allowedDependencies = <String, Set<String>>{
  'app_core': {},
  'design_system': {},
  'notifications': {'app_core'},
  'supabase_client': {'app_core'},
  'auth': {'app_core', 'design_system', 'supabase_client'},
  'habits': {'app_core', 'design_system', 'supabase_client'},
  'profile': {'app_core', 'design_system', 'supabase_client'},
  'tracking': {'app_core', 'design_system', 'supabase_client', 'habits'},
  'analytics': {'app_core', 'design_system', 'habits', 'tracking'},
  'challenges': {
    'app_core',
    'design_system',
    'supabase_client',
    'habits',
    'tracking',
  },
  'achievements': {
    'app_core',
    'design_system',
    'supabase_client',
    'habits',
    'tracking',
  },
  _app: {
    'app_core',
    'design_system',
    'notifications',
    'supabase_client',
    ..._features,
  },
};

/// External packages that only the listed workspace packages may use.
const _restrictedPackages = <String, Set<String>>{
  'go_router': {_app},
  'supabase_flutter': {'supabase_client'},
  'supabase': {'supabase_client'},
  'flutter_local_notifications': {'notifications'},
  'phosphor_flutter': {'design_system'},
  'fl_chart': {'analytics'},
  // Ruled out by the project brief.
  'get_it': {},
  'injectable': {},
  'freezed': {},
  'freezed_annotation': {},
};

/// Packages that must never appear in an import inside `domain/`.
const _bannedInDomain = {
  'flutter',
  'flutter_bloc',
  'supabase_client',
  'supabase_flutter',
  'shared_preferences',
  'design_system',
};

/// For each layer of a feature, the layers it must not import.
const _bannedLayers = <String, Set<String>>{
  'domain': {'data', 'presentation'},
  'data': {'presentation'},
  'presentation': {'data'},
};

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Checks every workspace member listed in [root]'s pubspec and returns one
/// message per broken rule.
List<String> checkWorkspace(Directory root) {
  final members = _readYaml(p.join(root.path, 'pubspec.yaml'))['workspace'];
  return [
    for (final member in members as YamlList)
      ..._checkPackage(root, Directory(p.join(root.path, member as String))),
  ];
}

List<String> _checkPackage(Directory root, Directory package) {
  final pubspecPath = p.join(package.path, 'pubspec.yaml');
  final pubspec = _readYaml(pubspecPath);
  final name = pubspec['name'] as String;
  if (!allowedDependencies.containsKey(name)) {
    return ['$name: not listed in tool/boundaries.dart'];
  }
  final dependencies = {
    ...?(pubspec['dependencies'] as YamlMap?)?.keys.cast<String>(),
    ...?(pubspec['dev_dependencies'] as YamlMap?)?.keys.cast<String>(),
  };
  String relative(String path) =>
      p.url.joinAll(p.split(p.relative(path, from: root.path)));

  return [
    for (final dependency in dependencies)
      if (dependencyViolation(name, dependency) case final violation?)
        '${relative(pubspecPath)}: $violation',
    for (final folder in ['lib', 'test', 'integration_test'])
      for (final file in _dartFiles(Directory(p.join(package.path, folder))))
        for (final violation in importViolations(
          package: name,
          path: p.url.joinAll(
            p.split(p.relative(file.path, from: package.path)),
          ),
          source: file.readAsStringSync(),
        ))
          '${relative(file.path)}: $violation',
  ];
}

/// Why [package] must not depend on [dependency], or null if it may.
String? dependencyViolation(String package, String dependency) {
  if (allowedDependencies.containsKey(dependency) &&
      dependency != package &&
      !allowedDependencies[package]!.contains(dependency)) {
    return '$package must not depend on $dependency';
  }
  final users = _restrictedPackages[dependency];
  if (users != null && !users.contains(package)) {
    return '$package must not use $dependency';
  }
  if (package == 'app_core' && dependency.startsWith('flutter')) {
    return 'app_core must stay pure Dart, without $dependency';
  }
  return null;
}

/// Every broken rule in the imports and exports of one file.
///
/// [path] is relative to the package and uses `/`, such as
/// `lib/src/domain/habit.dart`.
List<String> importViolations({
  required String package,
  required String path,
  required String source,
}) {
  final inLib = p.url.isWithin('lib', path);
  final layer = inLib ? _layerOf(path) : null;
  final violations = <String>[];

  for (final match in _directive.allMatches(source)) {
    final uri = match.group(1)!;
    if (uri.startsWith('dart:')) {
      if (layer == 'domain' && uri == 'dart:ui') {
        violations.add('domain must not import $uri');
      }
      continue;
    }

    final String target;
    final String targetPath;
    if (uri.startsWith('package:')) {
      final segments = uri.substring('package:'.length).split('/');
      target = segments.first;
      targetPath = p.url.joinAll(['lib', ...segments.skip(1)]);
    } else {
      target = package;
      targetPath = p.url.normalize(p.url.join(p.url.dirname(path), uri));
    }

    if (target == package) {
      final targetLayer = _layerOf(targetPath);
      if (_bannedLayers[layer]?.contains(targetLayer) ?? false) {
        violations.add('$layer must not import $targetLayer ($uri)');
      }
      continue;
    }

    if (dependencyViolation(package, target) case final violation?) {
      violations.add('$violation ($uri)');
    }
    if (allowedDependencies.containsKey(target) &&
        p.url.isWithin('lib/src', targetPath)) {
      violations.add('import the public library of $target, not $uri');
    }
    if (layer == 'domain' && _bannedInDomain.contains(target)) {
      violations.add('domain must not import $uri');
    }
    if (layer == 'presentation' && target == 'supabase_client') {
      violations.add('presentation must not import $uri');
    }
  }
  return violations;
}

/// The layer that a path such as `lib/src/domain/habit.dart` belongs to.
String? _layerOf(String path) {
  final segments = p.url.split(path);
  if (segments.length < 4 || segments[0] != 'lib' || segments[1] != 'src') {
    return null;
  }
  return _bannedLayers.containsKey(segments[2]) ? segments[2] : null;
}

YamlMap _readYaml(String path) =>
    loadYaml(File(path).readAsStringSync()) as YamlMap;

Iterable<File> _dartFiles(Directory directory) => directory.existsSync()
    ? directory
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
    : const [];
