import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// The component themes live in part files so this library stays readable
// while they share its private helpers. AppTheme.light is the only public
// API.
part 'src/app_button_themes.dart';
part 'src/app_control_themes.dart';
part 'src/app_input_themes.dart';
part 'src/app_surface_themes.dart';

/// Builds the app's [ThemeData] from the theme tokens only (research R5).
///
/// V1 is light-only: there is no dark theme.
abstract final class AppTheme {
  // Material merges a per-script "geometry" text theme (sizes, line
  // heights, letter spacing) under ours whenever Theme.of localizes the
  // theme. Our styles leave `height` and `letterSpacing` null on purpose
  // (the font's natural line height, as the exports use), so M3's values
  // (bodyLarge 1.5, labelLarge 0.1, …) would fill them in, and Arabic would
  // get the `tall` geometry. These geometries keep only what Material needs
  // to lay text out, each script's baseline (InputDecorator, for one,
  // requires it), so our styles come through exactly as AppTypography
  // builds them. `inherit: false` matches Material's own geometry.
  static TextTheme _baselineOnly(TextBaseline baseline) {
    final style = TextStyle(inherit: false, textBaseline: baseline);
    return TextTheme(
      displayLarge: style,
      displayMedium: style,
      displaySmall: style,
      headlineLarge: style,
      headlineMedium: style,
      headlineSmall: style,
      titleLarge: style,
      titleMedium: style,
      titleSmall: style,
      bodyLarge: style,
      bodyMedium: style,
      bodySmall: style,
      labelLarge: style,
      labelMedium: style,
      labelSmall: style,
    );
  }

  /// The light theme for [locale]: Arabic gets the Arabic text styles
  /// (research R2), every other language the English ones.
  ///
  /// The tokens are ScreenUtil-scaled, so call this inside the
  /// `ScreenUtilInit` builder.
  static ThemeData light(Locale locale) {
    final text = locale.languageCode == 'ar'
        ? AppTypography.ar
        : AppTypography.en;

    // ColorScheme.light rather than fromSeed: fromSeed shifts the tones, and
    // the mapped roles must equal the brand tokens exactly. The containers
    // are kept from 001 because without them they default to raspberry.
    // onPrimary and surface are White, which is already their default.
    const colorScheme = ColorScheme.light(
      primary: AppColors.raspberry,
      primaryContainer: AppColors.blush,
      onPrimaryContainer: AppColors.raspberryDeep,
      secondary: AppColors.navy,
      onSecondary: AppColors.white,
      onSurface: AppColors.ink,
      error: AppColors.raspberryDeep,
      outline: AppColors.lineStrong,
      outlineVariant: AppColors.line,
    );

    final iconTheme = IconThemeData(
      color: AppColors.navy,
      size: AppIconSizes.nav,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      fontFamily: AppTypography.fontFamily,
      typography: Typography.material2021(
        platform: defaultTargetPlatform,
        colorScheme: colorScheme,
        // The same baselines as Material's 2021 geometries: ideographic
        // for dense (CJK) scripts, alphabetic for the others, Arabic's
        // `tall` included.
        englishLike: _baselineOnly(TextBaseline.alphabetic),
        dense: _baselineOnly(TextBaseline.ideographic),
        tall: _baselineOnly(TextBaseline.alphabetic),
      ),
      textTheme: text.toTextTheme(),
      extensions: [AppColorsExtension.light, text],
      scaffoldBackgroundColor: AppColors.ghost,
      // The design shows no ripple; pressed states are the flat overlays
      // from AppStateTokens (R13).
      splashFactory: NoSplash.splashFactory,
      // Every target stays at least 48 x 48 on every platform (CLAUDE.md
      // §8), not only on mobile, where padded is already the default.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: iconTheme,
      primaryIconTheme: iconTheme,
      textSelectionTheme: _textSelectionTheme(),
      scrollbarTheme: _scrollbarTheme(),
      inputDecorationTheme: _inputDecorationTheme(text),
      elevatedButtonTheme: _elevatedButtonTheme(text),
      outlinedButtonTheme: _outlinedButtonTheme(text),
      textButtonTheme: _textButtonTheme(text),
      iconButtonTheme: _iconButtonTheme(),
      appBarTheme: _appBarTheme(text),
      cardTheme: _cardTheme(),
      chipTheme: _chipTheme(text),
      bottomNavigationBarTheme: _bottomNavigationBarTheme(text),
      dividerTheme: _dividerTheme(),
      progressIndicatorTheme: _progressIndicatorTheme(),
      checkboxTheme: _checkboxTheme(),
      radioTheme: _radioTheme(),
      switchTheme: _switchTheme(),
      snackBarTheme: _snackBarTheme(text),
      dialogTheme: _dialogTheme(text),
      bottomSheetTheme: _bottomSheetTheme(),
    );
  }
}

/// [color] as drawn by a disabled control: the whole control at
/// [AppStateTokens.disabledOpacity] (R13). Every token it is used on is
/// opaque, so setting the alpha equals fading the control.
Color _disabled(Color color) =>
    color.withValues(alpha: AppStateTokens.disabledOpacity);

/// The flat overlay a control shows while pressed, hovered or focused,
/// instead of a ripple (R13). [overlay] is one of the AppStateTokens
/// pressed overlays.
WidgetStateProperty<Color?> _interactionOverlay(Color overlay) =>
    WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)
          ? overlay
          : null,
    );

/// [enabled] normally and its faded form when disabled.
WidgetStateProperty<Color> _fadeWhenDisabled(Color enabled) =>
    WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.disabled) ? _disabled(enabled) : enabled,
    );

/// [selected] or [unselected] by the selected state, each faded when
/// disabled. Used by the selection controls and the chip.
///
/// A [WidgetStateColor] so it also works where Material takes a plain
/// [Color] and resolves it by state, such as a chip label's colour.
WidgetStateColor _bySelection({
  required Color selected,
  required Color unselected,
}) => WidgetStateColor.resolveWith((states) {
  final color = states.contains(WidgetState.selected) ? selected : unselected;
  return states.contains(WidgetState.disabled) ? _disabled(color) : color;
});
