import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's Settings page for this app, where the student can
/// allow what they refused (spec 007 US8, research R11).
///
/// Only iOS has a link for it (`app-settings:`). On Android a refusal
/// never needs it: the pickers there ask for no permission. So [canOpen]
/// is false off iOS, and the screen leaves its "Open Settings" button out.
/// It never throws: a launcher that fails is a "no".
class AppSettingsOpener {
  /// Creates the opener. [logger] gets a warning when the launcher fails.
  const AppSettingsOpener({required AppLogger logger}) : _logger = logger;

  final AppLogger _logger;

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
}
