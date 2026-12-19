import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// A `url_launcher` platform that opens nothing: it records each launch
/// and answers [result], and answers [canLaunch] to every check.
///
/// Install it with [installFakeUrlLauncher], which puts the real platform
/// back when the test ends.
final class FakeUrlLauncher extends UrlLauncherPlatform {
  /// The URLs launched, in order, with their options.
  final List<(String, LaunchOptions)> launches = [];

  /// What each launch answers: whether the page opened.
  bool result = true;

  /// What each `canLaunchUrl` check answers.
  bool canLaunchResult = true;

  /// The URLs `canLaunchUrl` was asked about, in order.
  final List<String> checks = [];

  /// When set, every check throws it, like a broken plugin.
  Exception? checkError;

  /// When set, every launch throws it.
  Exception? launchError;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async {
    checks.add(url);
    if (checkError case final error?) throw error;
    return canLaunchResult;
  }

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launches.add((url, options));
    if (launchError case final error?) throw error;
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
