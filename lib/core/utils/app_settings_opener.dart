import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's Settings page for this app, where the student can
/// allow what they refused (spec 007 US8, research R11).
///
/// Only iOS has a link for it (`app-settings:`). On Android a refusal
/// never needs it: the pickers there ask for no permission. So [canOpen]
/// is false off iOS, and the screen leaves its "Open Settings" button out.
/// It never throws: a launcher that fails is a "no".
///
/// Notifications (spec 008, research R15) also need the Android notification
/// settings and the question "can the system still ask?", which only Kotlin
/// can answer; they go through the `applyuni/notifications` channel.
class AppSettingsOpener {
  /// Creates the opener. [logger] gets a warning when the launcher fails;
  /// [channel] replaces the real notifications channel in tests.
  const AppSettingsOpener({
    required AppLogger logger,
    MethodChannel channel = const MethodChannel(notificationsChannelName),
  }) : _logger = logger,
       _channel = channel;

  /// The notifications channel's name, shared with `MainActivity.kt`.
  static const String notificationsChannelName = 'applyuni/notifications';

  final AppLogger _logger;
  final MethodChannel _channel;

  // The platform is read at each call, so a test can override it with
  // `debugDefaultTargetPlatformOverride`.
  static final Uri _settings = Uri.parse('app-settings:');

  bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  /// Whether [open] can take the student to Settings on this phone.
  Future<bool> canOpen() async {
    if (!_isIos) return false;
    try {
      return await canLaunchUrl(_settings);
    } on Object {
      _logger.warning('App settings check failed');
      return false;
    }
  }

  /// Opens this app's page in the phone's Settings; does nothing where
  /// [canOpen] is false, or when the launcher fails.
  Future<void> open() async {
    if (!await canOpen()) return;
    try {
      await launchUrl(_settings, mode: LaunchMode.externalApplication);
    } on Object {
      _logger.warning('App settings launch failed');
    }
  }

  /// Whether the system can still show its notification question.
  ///
  /// Android asks the native side (`shouldShowRequestPermissionRationale`
  /// for `POST_NOTIFICATIONS` on Android 13 and up, `false` below). iOS
  /// answers `false`: there the decision uses the permission status, not
  /// this. A native side that fails is a "no", logged by its type.
  Future<bool> canAskNotificationsAgain() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('canAskAgain') ?? false;
    } on Object catch (e) {
      _logger.warning('Notification ask check failed: ${e.runtimeType}');
      return false;
    }
  }

  /// Opens this app's notification settings: the Android notification page
  /// (the app's details page when the phone has none), or this app's page
  /// in iOS Settings. Does nothing elsewhere, or when the phone refuses.
  Future<void> openNotificationSettings() async {
    if (_isIos) return open();
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('openSettings');
    } on Object catch (e) {
      _logger.warning('Notification settings launch failed: ${e.runtimeType}');
    }
  }
}
