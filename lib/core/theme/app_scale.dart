import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The one place outside `ScreenUtilInit` that sets what the scaled tokens
/// measure.
///
/// Scaling stays inside `core/theme/` (CLAUDE.md §8): the app shell hands
/// the metrics of its canvas here instead of importing ScreenUtil itself.
abstract final class AppScale {
  /// Makes every `.w`, `.sp` and `.r` token scale from [canvas] instead of
  /// the whole screen.
  ///
  /// The design size, `minTextAdapt` and `splitScreenMode` set by
  /// `ScreenUtilInit` are kept. Call it inside `ScreenUtilInit`'s builder,
  /// before the theme is built.
  static void measureFrom(MediaQueryData canvas) =>
      ScreenUtil.configure(data: canvas);
}
