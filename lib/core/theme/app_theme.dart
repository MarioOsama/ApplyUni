import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Builds the app's [ThemeData] from the theme tokens only.
///
/// V1 is light-only: there is no dark theme.
abstract final class AppTheme {
  /// The light theme.
  ///
  /// The text styles are ScreenUtil-scaled, so call this inside the
  /// `ScreenUtilInit` builder.
  static ThemeData light() {
    // ColorScheme.light rather than fromSeed: fromSeed shifts the tones, and
    // the mapped roles must equal the brand tokens exactly. Roles without a
    // brand token (such as error) keep the Material defaults. onPrimary is
    // omitted only because its default already equals AppColors.white.
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      primaryContainer: AppColors.tint,
      onPrimaryContainer: AppColors.primaryAccessible,
      secondary: AppColors.navy,
      onSecondary: AppColors.white,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surface,
      // Buttons take the brand primary from the colour scheme; their labels
      // stay large enough for that to pass contrast (see labelLarge).
      textTheme: AppTypography.textTheme,
    );
  }
}
