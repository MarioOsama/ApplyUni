import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Text style tokens, with sizes scaled through `.sp`.
///
/// These are placeholders on the default font until spec 002 bundles the
/// brand font, Cairo. They are getters because ScreenUtil is only
/// initialised at runtime, so read them inside the `ScreenUtilInit` subtree.
abstract final class AppTypography {
  /// Page titles.
  static TextStyle get headlineLarge => TextStyle(
    fontSize: 28.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  /// Section titles.
  static TextStyle get headlineMedium => TextStyle(
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  /// App bar and card titles.
  static TextStyle get titleLarge => TextStyle(
    fontSize: 20.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  /// List item titles.
  static TextStyle get titleMedium => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  /// Emphasised body text.
  static TextStyle get bodyLarge => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  /// Default body text.
  static TextStyle get bodyMedium => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  /// Captions and helper text.
  static TextStyle get bodySmall => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  /// Button labels. No colour, so each button supplies its own foreground.
  ///
  /// Bold and never below [_labelLargeMinSize], so labels always count as
  /// large text for contrast checks (3:1). That lets buttons keep the brand
  /// [AppColors.primary]: white on it is about 4.1:1, and it on the surface
  /// about 3.9:1, both short of the 4.5:1 that smaller text needs.
  static TextStyle get labelLarge => TextStyle(
    fontSize: math.max(14.sp, _labelLargeMinSize),
    fontWeight: FontWeight.w700,
  );

  /// The smallest button-label size, in logical pixels.
  ///
  /// Deliberately not scaled: `.sp` shrinks 14 to about 12.5 on a 360-wide
  /// phone, which would drop the labels out of the large-text rule.
  static const double _labelLargeMinSize = 14;

  /// The tokens above as a [TextTheme] for `ThemeData`.
  static TextTheme get textTheme => TextTheme(
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
  );
}
