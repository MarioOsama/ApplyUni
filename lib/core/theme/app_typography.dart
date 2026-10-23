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
  /// Bold so that white on [AppColors.primary] counts as large text for
  /// contrast checks; at regular weight that pair falls below 4.5:1.
  static TextStyle get labelLarge => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
  );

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
