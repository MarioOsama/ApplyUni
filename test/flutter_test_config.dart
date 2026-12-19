import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';

/// Runs before every test file: loads the app's real fonts so widget tests
/// lay text out with Cairo's metrics, not the test font's (research R16).
///
/// `flutter test` picks this file up by name for every test below `test/`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // FontLoader talks to the engine through the binding.
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAppFonts();
  await testMain();
}
