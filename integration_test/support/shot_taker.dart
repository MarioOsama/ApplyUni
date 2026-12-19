import 'dart:io';

import 'package:integration_test/integration_test.dart';

import 'shot_log.dart';

/// Takes the pictures: asks the host (the test driver)
/// for the simulator's screenshot, which has the 9:41 status bar. If the host
/// does not answer, the integration test plugin captures the app window
/// instead (no status bar).
class ShotTaker {
  /// Creates a taker that uses the integration test binding.
  ShotTaker(this._binding);

  final IntegrationTestWidgetsFlutterBinding _binding;

  // The host looks for these files in the app's container (test_driver).
  final Directory _directory = Directory(
    '${Directory.systemTemp.path}/shots_handshake',
  );
  var _hostWorks = true;
  var _first = true;

  /// Takes the picture [name] (`<locale>/<NN>_<shot>`), of what is on
  /// screen now. The caller has already waited for the screen to settle.
  Future<void> take(String name) async {
    shotLog('shot $name');
    // The caller's last frame is on screen; a beat lets the GPU present it
    // before the host's native capture (a masking overlay included).
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (_hostWorks) await _askHost(name);
    // The window's own picture, which the plugin hands to the host when the
    // test ends. Taken only when the host's picture is not available: every
    // picture would otherwise travel through the VM service as text.
    if (!_hostWorks) await _binding.takeScreenshot(name);
  }

  Future<void> _askHost(String name) async {
    await _directory.create(recursive: true);
    final ack = File('${_directory.path}/ack');
    if (ack.existsSync()) ack.deleteSync();
    // Written aside and renamed, so the host never reads half a name.
    File('${_directory.path}/request.tmp')
      ..writeAsStringSync(name)
      ..renameSync('${_directory.path}/request');
    // The host's script starts after the app, so the first answer may be
    // late.
    final limit = _first
        ? const Duration(minutes: 3)
        : const Duration(minutes: 1);
    _first = false;
    final end = DateTime.now().add(limit);
    while (DateTime.now().isBefore(end)) {
      if (ack.existsSync() && ack.readAsStringSync().trim() == name) {
        ack.deleteSync();
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    _hostWorks = false;
    final request = File('${_directory.path}/request');
    if (request.existsSync()) request.deleteSync();
    shotLog(
      'the host did not answer: window pictures only (no status bar) '
      'from here on',
    );
  }
}
