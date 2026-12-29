import 'dart:async';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

import 'png_alpha.dart';

/// Host side of the store-screenshot run (`integration_test/
/// store_screenshots_test.dart`), started by `flutter drive`.
///
/// On iOS there are two sources of pictures, both written as PNGs without
/// alpha:
///
/// 1. The simulator's own screenshot (`xcrun simctl io screenshot`), taken
///    while the test waits for it: it has the full screen with the status
///    bar the workflow overrode to 9:41. The test asks for it through a file
///    in the app's temporary folder (the simulator's files are on this
///    machine) and waits for the answer.
/// 2. The app window's picture, sent by the integration test plugin when the
///    test ends. It has no status bar. It is only the fallback, if the
///    handshake above did not work.
///
/// On Android (the Google Play pictures, `SHOTS_TARGET=play`) the second
/// source is the only one, under `native/`; leave `SHOTS_UDID` and
/// `SHOTS_BUNDLE_ID` unset.
///
/// Environment: `SHOTS_OUT` (output folder), `SHOTS_DEVICE` (file name
/// prefix, such as `iPhone69` or `phone`), `SHOTS_UDID` and `SHOTS_BUNDLE_ID`
/// (the iOS simulator and the installed app).
Future<void> main() async {
  final env = Platform.environment;
  final out = env['SHOTS_OUT'] ?? 'build/store_screenshots';
  final device = env['SHOTS_DEVICE'] ?? 'device';
  final udid = env['SHOTS_UDID'];
  final bundleId = env['SHOTS_BUNDLE_ID'];

  if (udid != null && bundleId != null) {
    _SimulatorWatcher(
      udid: udid,
      bundleId: bundleId,
      target: (name) => _target('$out/simulator', device, name),
    ).start();
  }

  await integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      final file = File(_target('$out/native', device, name));
      await file.parent.create(recursive: true);
      await file.writeAsBytes(stripPngAlpha(bytes));
      return true;
    },
  );
}

// `<folder>/<locale>/<device>_<shot>.png` for a name like `en-GB/01_explore`.
String _target(String folder, String device, String name) {
  final parts = name.split('/');
  final locale = parts.length > 1 ? parts.first : 'default';
  final shot = parts.last;
  return '$folder/$locale/${device}_$shot.png';
}

/// Answers the test's screenshot requests with the simulator's picture.
class _SimulatorWatcher {
  _SimulatorWatcher({
    required this.udid,
    required this.bundleId,
    required this.target,
  });

  final String udid;
  final String bundleId;
  final String Function(String name) target;

  String? _container;
  var _busy = false;

  void start() {
    Timer.periodic(const Duration(milliseconds: 300), (_) => _tick());
  }

  Future<void> _tick() async {
    if (_busy) return;
    _busy = true;
    try {
      final directory = await _handshakeDirectory();
      if (directory == null) return;
      final request = File('$directory/request');
      if (!request.existsSync()) return;
      final name = request.readAsStringSync().trim();
      request.deleteSync();
      final file = File(target(name));
      await file.parent.create(recursive: true);
      final result = await Process.run('xcrun', [
        'simctl',
        'io',
        udid,
        'screenshot',
        '--type=png',
        file.path,
      ]);
      if (result.exitCode != 0) {
        stderr.writeln('simctl screenshot failed for $name');
        return;
      }
      file.writeAsBytesSync(stripPngAlpha(file.readAsBytesSync()));
      File('$directory/ack').writeAsStringSync(name);
    } on Object catch (error) {
      stderr.writeln('screenshot watcher: ${error.runtimeType}');
    } finally {
      _busy = false;
    }
  }

  // The folder the test writes its request into: its temporary folder, which
  // is inside the app's container on a simulator. Other folders of the
  // container, and this machine's /tmp, are tried in case the temporary
  // folder is somewhere else.
  Future<String?> _handshakeDirectory() async {
    final container = _container ??= await _appContainer();
    final candidates = [
      if (container != null) ...[
        '$container/tmp/shots_handshake',
        '$container/Library/Caches/shots_handshake',
        '$container/Documents/shots_handshake',
      ],
      '/tmp/shots_handshake',
    ];
    for (final candidate in candidates) {
      if (File('$candidate/request').existsSync()) return candidate;
    }
    return null;
  }

  Future<String?> _appContainer() async {
    final result = await Process.run('xcrun', [
      'simctl',
      'get_app_container',
      udid,
      bundleId,
      'data',
    ]);
    if (result.exitCode != 0) return null;
    final path = (result.stdout as String).trim();
    return path.isEmpty ? null : path;
  }
}
