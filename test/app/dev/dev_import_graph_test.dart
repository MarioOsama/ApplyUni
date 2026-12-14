// Prod must not compile the dev tools (spec 002 R11, FR-049; spec 009 T010):
// walks the import graph from each entry point and checks what it reaches.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _package = 'apply_uni_app';
const String _devFolder = 'lib/app/dev/';
const String _tokenPage = 'lib/app/dev/firebase_token_page.dart';

// `import 'x';`, `export 'x';` and the alternatives of a conditional one
// (`if (dart.library.io) 'x'`).
final RegExp _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]([^;]*);''',
  multiLine: true,
);
final RegExp _conditionalUri = RegExp(r'''if\s*\([^)]*\)\s*['"]([^'"]+)['"]''');

/// The project files (`lib/...`) reachable from [entry] by import or
/// export, entry included. Packages outside this one are not followed.
Set<String> _reachableFrom(String entry) {
  final seen = <String>{};
  final pending = [entry];
  while (pending.isNotEmpty) {
    final path = pending.removeLast();
    if (!seen.add(path)) continue;
    final file = File(path);
    if (!file.existsSync()) continue;
    final source = file.readAsStringSync();
    for (final match in _directive.allMatches(source)) {
      final uris = [
        match[1]!, // The regex has this group whenever it matches.
        for (final alt in _conditionalUri.allMatches(match[2] ?? ''))
          alt[1]!, // Same: the alternative's group is not optional.
      ];
      for (final uri in uris) {
        final target = _resolve(path, uri);
        if (target != null) pending.add(target);
      }
    }
  }
  return seen;
}

/// [uri] as a project path, resolved from the file at [from], or null for
/// `dart:` and other packages.
String? _resolve(String from, String uri) {
  const prefix = 'package:$_package/';
  if (uri.startsWith(prefix)) return 'lib/${uri.substring(prefix.length)}';
  if (uri.contains(':')) return null;
  return File(from).parent.uri
      .resolve(uri)
      .toFilePath()
      .replaceFirst(
        '${Directory.current.path}${Platform.pathSeparator}',
        '',
      );
}

void main() {
  test('the dev entry point reaches the token action (the walk works)', () {
    final reached = _reachableFrom('lib/main_dev.dart');

    expect(reached, contains(_tokenPage));
    expect(reached, contains('lib/app/dev/dev_tools_page.dart'));
  });

  test('the prod entry point does not reach the token action', () {
    expect(_reachableFrom('lib/main_prod.dart'), isNot(contains(_tokenPage)));
  });

  test('the prod entry point reaches nothing under lib/app/dev/', () {
    final dev = _reachableFrom(
      'lib/main_prod.dart',
    ).where((path) => path.startsWith(_devFolder)).toList();

    expect(dev, isEmpty);
  });
}
