import 'dart:convert';
import 'dart:io';

/// Root of the captured API responses, relative to the package root.
///
/// `flutter test` runs with the package root as the working directory, so a
/// relative path works both locally and in CI.
const String fixturesRoot = 'test/fixtures/api';

/// Reads `test/fixtures/api/<path>` and decodes it as a JSON object.
///
/// [path] is relative to [fixturesRoot], e.g. `core/not_found_404_empty.json`.
/// Throws if the file is missing or is not a JSON object, so a typo in a
/// fixture name fails the test loudly.
Map<String, Object?> fixture(String path) {
  final content = File('$fixturesRoot/$path').readAsStringSync();
  return jsonDecode(content) as Map<String, Object?>;
}
