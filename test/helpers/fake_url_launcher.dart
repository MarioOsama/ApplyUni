import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// A `url_launcher` platform that opens nothing: it records each launch
/// and answers [result].
///
/// Install it with [installFakeUrlLauncher], which puts the real platform
/// back when the test ends.
final class FakeUrlLauncher extends UrlLauncherPlatform {
  /// The URLs launched, in order, with their options.
  final List<(String, LaunchOptions)> launches = [];

  /// What each launch answers: whether the page opened.
  bool result = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launches.add((url, options));
    return result;
  }
}

/// Replaces `UrlLauncherPlatform.instance` with a [FakeUrlLauncher] for the
/// current test.
FakeUrlLauncher installFakeUrlLauncher() {
  final real = UrlLauncherPlatform.instance;
  final fake = FakeUrlLauncher();
  UrlLauncherPlatform.instance = fake;
  addTearDown(() => UrlLauncherPlatform.instance = real);
  return fake;
}
