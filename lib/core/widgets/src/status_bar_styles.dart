import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The two status-bar looks the nav bars use (FR-037): dark icons over the
/// white header, light icons over the hero photo.
///
/// The SDK's `SystemUiOverlayStyle.dark` and `.light` also set the Android
/// navigation bar (to black), which would paint it under a white tab or
/// action bar. These set the status bar only and leave every
/// `systemNavigationBar…` field null, so the bottom bars keep theirs.
abstract final class StatusBarStyles {
  /// Dark status-bar icons on a transparent status bar, for light headers.
  ///
  /// Android reads [SystemUiOverlayStyle.statusBarIconBrightness]; iOS reads
  /// [SystemUiOverlayStyle.statusBarBrightness], which names the background
  /// rather than the icons, hence the opposite value.
  static const SystemUiOverlayStyle darkIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  /// Light status-bar icons on a transparent status bar, for the hero
  /// photo under its navy scrim.
  static const SystemUiOverlayStyle lightIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );
}
