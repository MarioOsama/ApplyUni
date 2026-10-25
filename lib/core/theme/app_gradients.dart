import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:flutter/painting.dart';

/// Gradient tokens (spec 002 data-model §1, research R7, FR-043).
///
/// Both run top-start to bottom-end with directional alignments. Flutter
/// resolves them against the ambient `TextDirection` when it paints, so the
/// angle is 135° in English and mirrors to 225° in Arabic with no extra code
/// (FR-045). They are `const` because they only read const colour tokens.
abstract final class AppGradients {
  /// The primary fill: Raspberry Deep → Raspberry.
  ///
  /// Used by every filled surface with white text (primary Button, primary
  /// ActionBar, EmptyState primary action). It deviates from the export's
  /// Raspberry → Raspberry Light, where white text drops to about 2.7:1;
  /// here the weakest stop is 4.12:1, which is why text on it must be at
  /// the 18 pt bold Button style or larger (FR-043).
  static const LinearGradient primary = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [AppColors.raspberryDeep, AppColors.raspberry],
  );

  /// The export's original primary gradient: Raspberry → Raspberry Light.
  ///
  /// Kept **only** for the dev gallery's deviation panel, which shows it
  /// next to [primary] so Maro can review the change (FR-040, FR-043). No
  /// app surface may use it: white text on its light end fails contrast.
  static const LinearGradient exportPrimary = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [AppColors.raspberry, AppColors.raspberryLight],
  );
}
