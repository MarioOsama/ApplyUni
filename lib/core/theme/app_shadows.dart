import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shadow tokens, scaled to the 402 x 874 design frame.
///
/// These are placeholders until the design system lands in spec 002. They
/// are getters because ScreenUtil is only initialised at runtime, so read
/// them inside the `ScreenUtilInit` subtree.
abstract final class AppShadows {
  /// A soft navy-tinted shadow for cards on the page background.
  static List<BoxShadow> get card => [
    BoxShadow(
      color: AppColors.navy.withValues(alpha: 0.08),
      blurRadius: 16.r,
      offset: Offset(0, 4.h),
    ),
  ];
}
