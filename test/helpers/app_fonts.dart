import 'dart:io';

import 'package:flutter/services.dart';

/// Cairo's six static weights, relative to the package root.
///
/// They all go into one `Cairo` family: the engine picks the file for a
/// `FontWeight` from each file's own weight class (400 to 900), as it does
/// in the app with the `weight:` entries in `pubspec.yaml`.
const List<String> _cairoFiles = [
  'assets/fonts/cairo/Cairo-Regular.ttf',
  'assets/fonts/cairo/Cairo-Medium.ttf',
  'assets/fonts/cairo/Cairo-SemiBold.ttf',
  'assets/fonts/cairo/Cairo-Bold.ttf',
  'assets/fonts/cairo/Cairo-ExtraBold.ttf',
  'assets/fonts/cairo/Cairo-Black.ttf',
];

/// Lucide's icon font, relative to the package root.
const String _lucideFile = 'assets/fonts/lucide/lucide.ttf';

/// Registers the app's bundled fonts, Cairo and Lucide, with the test engine.
///
/// `flutter test` does not load `pubspec.yaml` fonts: every family falls
/// back to the test font, whose glyphs are squares with a 1.0 line height.
/// Cairo's natural line height is 1.874 (research R2), so overflow checks
/// run with the test font would pass layouts that overflow on a device.
///
/// The files are read from disk because `flutter test` runs with the
/// package root as the working directory. Call it once per test isolate,
/// after the binding is initialised; `test/flutter_test_config.dart` does.
Future<void> loadAppFonts() async {
  final cairo = FontLoader('Cairo');
  for (final path in _cairoFiles) {
    cairo.addFont(_readFont(path));
  }
  final lucide = FontLoader('Lucide')..addFont(_readFont(_lucideFile));
  await Future.wait([cairo.load(), lucide.load()]);
}

Future<ByteData> _readFont(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.sublistView(bytes);
}
