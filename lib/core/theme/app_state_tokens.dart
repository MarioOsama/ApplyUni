import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Interaction-state tokens (spec 002 research R13, FR-051).
///
/// The design draws only resting states, so disabled, pressed, loading and
/// focus are derived. Each has one rule, applied the same way by every
/// component, and lives here so no component invents its own. The gallery
/// labels them "derived" for Maro's review.
///
/// The sizes are dimensions, so they scale with `.w` like every other
/// dimension (research R4), like the strokes in
/// `AppStrokes`. They are getters because ScreenUtil is only initialised at
/// runtime, so read them inside the `ScreenUtilInit` subtree. The overlays
/// are getters because `Color.withValues` is not const.
abstract final class AppStateTokens {
  /// A disabled control is drawn whole at 40% opacity (R13).
  static const double disabledOpacity = 0.4;

  /// A row about to be removed is drawn whole at 60% opacity: AP.2's
  /// "Removed" universities (Maro 2026-11-12), as the frame draws them.
  static const double removedOpacity = 0.6;

  /// Pressed overlay on filled controls (the primary gradient, navy):
  /// white at 12%, because a dark overlay would muddy the brand colour.
  static Color get pressedOverlayOnFilled =>
      AppColors.white.withValues(alpha: 0.12);

  /// Pressed overlay on light controls (outline, text, chip, row, card,
  /// tile, tab): navy at 8%, the design's own ink colour.
  static Color get pressedOverlayOnLight =>
      AppColors.navy.withValues(alpha: 0.08);

  /// The button's loading spinner: 22 at the design size. It replaces the
  /// label without changing the button's size.
  static double get loadingIndicatorSize => 22.w;

  /// The loading spinner's stroke: 2.5 at the design size.
  static double get loadingStroke => 2.5.w;

  /// The keyboard / switch-access focus ring: a 2-wide navy outline at the
  /// design size, following the control's shape.
  static double get focusRingWidth => 2.w;

  /// The gap between a control and its focus ring: 2 at the design size,
  /// so the ring stays visible against the control's own border.
  static double get focusRingGap => 2.w;
}
