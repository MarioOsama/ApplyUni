import 'dart:async';

import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:flutter/services.dart';

/// Keeps a screen's contents out of screenshots, screen recordings and the
/// app switcher while it is on (spec 007 FR-022a, research R10).
///
/// What the phone can block differs: Android blocks all three with
/// `FLAG_SECURE`; iOS can only cover the app switcher's snapshot and report
/// when the screen is being recorded or mirrored, so the screen hides its
/// own contents then. Neither call ever throws: a phone or a test with no
/// native side simply gets no protection.
abstract interface class ScreenPrivacy {
  /// Turns protection on.
  ///
  /// Calls may be nested (two previews, or a page pushed again): protection
  /// stays on until every [enable] has had its [disable].
  Future<void> enable();

  /// Ends one [enable]; protection goes off when the last one ends.
  ///
  /// A [disable] with no matching [enable] does nothing.
  Future<void> disable();

  /// Whether the screen is being recorded or mirrored, as a broadcast
  /// stream of changes.
  ///
  /// Only iOS reports it, and only while protection is on (right after
  /// [enable] it sends the current state). Android never emits.
  Stream<bool> get captured;
}

/// The [ScreenPrivacy] that talks to the native code over the
/// `apply_uni/screen_privacy` channel.
///
/// Nesting is counted: only the first [enable] and the last [disable] reach
/// the native side, so a second preview can't clear protection early and a
/// page pushed twice can't leave it on. The count changes before the first
/// `await`, so calls reach the channel in the order they were made, and a
/// native error never unbalances it.
class MethodChannelScreenPrivacy implements ScreenPrivacy {
  /// Creates the wrapper. [logger] gets a warning when the native side
  /// fails; [channel] replaces the real channel in tests.
  MethodChannelScreenPrivacy({
    required AppLogger logger,
    MethodChannel channel = const MethodChannel(channelName),
  }) : _logger = logger,
       _channel = channel;

  /// The channel's name, shared with `MainActivity.kt` and
  /// `AppDelegate.swift`.
  static const String channelName = 'apply_uni/screen_privacy';

  final AppLogger _logger;
  final MethodChannel _channel;
  final StreamController<bool> _captured = StreamController<bool>.broadcast();

  // How many enables have not been disabled yet.
  int _holders = 0;
  bool _handlerInstalled = false;

  @override
  Stream<bool> get captured => _captured.stream;

  @override
  Future<void> enable() async {
    _listenToNative();
    if (_holders++ > 0) return;
    await _invoke('enable');
  }

  @override
  Future<void> disable() async {
    if (_holders == 0) return;
    if (--_holders > 0) return;
    await _invoke('disable');
  }

  // Installed on the first enable, not in the constructor, so building the
  // wrapper (a DI lookup) never touches the platform bindings.
  void _listenToNative() {
    if (_handlerInstalled) return;
    _handlerInstalled = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'captureChanged' && call.arguments is bool) {
        _captured.add(call.arguments as bool);
      }
    });
  }

  Future<void> _invoke(String method) async {
    try {
      await _channel.invokeMethod<void>(method);
    } on MissingPluginException {
      // A platform with no native side (a desktop run, a test).
      _logger.warning('Screen privacy $method failed: MissingPluginException');
    } on PlatformException {
      _logger.warning('Screen privacy $method failed: PlatformException');
    }
  }
}
