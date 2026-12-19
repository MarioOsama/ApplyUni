import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Elevation tokens from the Claude Design foundations (`elevation` in
/// `tokens.json`, spec 002 data-model §5).
///
/// The design is flat: cards and rows use [AppColors.line] borders, not
/// shadows. The foundations define two values, and no other shadow may be
/// added (002 FR-007), except [welcomeMark], which Maro approved for spec
/// 003 (plan, Complexity Tracking). They are getters because the shadow
/// reads ScreenUtil, which is only initialised at runtime, and
/// `Color.withValues` is not const.
abstract final class AppShadows {
  /// The segment control thumb's shadow (`elevation.segmentThumb`,
  /// `0 1px 3px` navy at 12%).
  ///
  /// Reserved for the segment control, which spec 002 defers (data-model
  /// §5), so nothing uses it yet. Offset and blur scale with `.w`, like
  /// every other dimension (research R4).
  static List<BoxShadow> get segmentThumb => [
    BoxShadow(
      color: AppColors.navy.withValues(alpha: 0.12),
      offset: Offset(0, 1.w),
      blurRadius: 3.w,
    ),
  ];

  /// The shadow under the white circle around Welcome's mark (spec 003,
  /// A.1: `0 12px 32px`, navy at 10%). Approved by Maro on 2026-10-27 as
  /// the one exception to 002's two elevation tokens.
  static List<BoxShadow> get welcomeMark => [
    BoxShadow(
      color: AppColors.navy.withValues(alpha: 0.10),
      offset: Offset(0, 12.w),
      blurRadius: 32.w,
    ),
  ];

  /// The in-app push banner's shadow (spec 008, N.8: `0 10px 30px`, ink
  /// at 22%). A third exception to 002's two elevation tokens; the frame is
  /// Claude-drawn, so Maro reviews it with the rest of N.8.
  static List<BoxShadow> get pushBanner => [
    BoxShadow(
      color: AppColors.ink.withValues(alpha: 0.22),
      offset: Offset(0, 10.w),
      blurRadius: 30.w,
    ),
  ];

  /// The scrim over the hero photo (`elevation.heroScrim`): navy at 45% at
  /// the top, fading to transparent navy 40% of the way down.
  ///
  /// It is a gradient, not a shadow, but it lives here because tokens.json
  /// files it under elevation. It keeps the hero's floating buttons and
  /// light status-bar icons readable on any photo.
  static LinearGradient get heroScrim => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.navy.withValues(alpha: 0.45),
      AppColors.navy.withValues(alpha: 0),
    ],
    stops: const [0, 0.4],
  );
}
