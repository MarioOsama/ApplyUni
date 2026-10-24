import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Spacing tokens, scaled to the 402 x 874 design frame.
///
/// These are placeholders until the design system lands in spec 002. They
/// are getters because ScreenUtil is only initialised at runtime, so read
/// them inside the `ScreenUtilInit` subtree.
abstract final class AppSpacing {
  /// Extra small: 4 at the design size.
  static double get xs => 4.w;

  /// Small: 8 at the design size.
  static double get sm => 8.w;

  /// Medium: 16 at the design size. The default page gutter.
  static double get md => 16.w;

  /// Large: 24 at the design size.
  static double get lg => 24.w;

  /// Extra large: 32 at the design size.
  static double get xl => 32.w;
}
