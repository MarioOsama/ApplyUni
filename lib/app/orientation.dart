import 'package:flutter/services.dart';

/// Locks the app to portrait (FR-046).
///
/// The design exists only at 402 × 874 portrait; a rotated layout was never
/// designed or tested. Android and iOS also declare portrait natively, so
/// there is no rotated frame before Flutter starts; this call keeps Flutter's
/// own orientation preference in step with them.
Future<void> lockPortrait() {
  return SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
}
