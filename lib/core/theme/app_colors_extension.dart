import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_tone_colors.dart';
import 'package:flutter/material.dart';

/// The semantic colour roles (spec 002 data-model §1, FR-002), read with
/// `context.appColors`.
///
/// Material's `ColorScheme` has no slot for success, warning, the status
/// badge tones, the tracker plumage or the shimmer, so they live in this
/// theme extension (research R5). Every role maps onto an existing
/// [AppColors] token: FR-002 forbids new colours.
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  /// Creates the role set. The app uses [light]; the constructor exists for
  /// [copyWith], [lerp] and tests.
  const AppColorsExtension({
    required this.primary,
    required this.primaryGradient,
    required this.error,
    required this.errorSurface,
    required this.errorBorder,
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
    required this.info,
    required this.infoInverse,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSecondaryOnTint,
    required this.statusRose,
    required this.statusApricot,
    required this.statusNeutral,
    required this.statusClosed,
    required this.statusSuccess,
    required this.plumage,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  /// The only role set in V1, which has no dark mode (CLAUDE.md §8).
  static const AppColorsExtension light = AppColorsExtension(
    primary: AppColors.raspberry,
    primaryGradient: AppGradients.primary,
    error: AppColors.raspberryDeep,
    errorSurface: AppColors.blush,
    errorBorder: AppColors.raspberry,
    success: AppColors.success,
    successSurface: AppColors.successTint,
    warning: AppColors.plumage2,
    warningSurface: AppColors.apricotTint,
    info: AppColors.navy,
    infoInverse: AppColors.white,
    textPrimary: AppColors.ink,
    textSecondary: AppColors.slate,
    textSecondaryOnTint: AppColors.slateDark,
    statusRose: AppToneColors(
      background: AppColors.blush,
      foreground: AppColors.raspberryDeep,
    ),
    statusApricot: AppToneColors(
      background: AppColors.plumage2,
      foreground: AppColors.navy,
    ),
    statusNeutral: AppToneColors(
      background: AppColors.ghost,
      foreground: AppColors.navy,
    ),
    statusClosed: AppToneColors(
      background: AppColors.line,
      foreground: AppColors.navy,
    ),
    statusSuccess: AppToneColors(
      background: AppColors.successTint,
      foreground: AppColors.successOnTint,
    ),
    plumage: [
      AppColors.plumage1,
      AppColors.plumage2,
      AppColors.plumage3,
      AppColors.plumage4,
      AppColors.plumage5,
    ],
    shimmerBase: AppColors.line,
    shimmerHighlight: AppColors.skeletonSoft,
  );

  /// Primary accent (Raspberry): unread dots, the heart, selected accents.
  final Color primary;

  /// Fill of every primary surface with white text: Raspberry Deep →
  /// Raspberry rather than the export's lighter gradient (FR-043).
  final LinearGradient primaryGradient;

  /// Error text (Raspberry Deep), which stays readable on [errorSurface].
  final Color error;

  /// Error field fill (Blush).
  final Color errorSurface;

  /// Error field border (Raspberry).
  final Color errorBorder;

  /// Success text and icons (Success): the valid check, "Added".
  final Color success;

  /// Success bubble fill (Success Tint).
  final Color successSurface;

  /// Action-needed accent (Plumage 2, apricot), one of the two plumage uses
  /// FR-003 allows outside the tracker.
  final Color warning;

  /// Action-needed row and note fill (Apricot Tint).
  final Color warningSurface;

  /// Info and offline fill or text (Navy).
  final Color info;

  /// Text and icons drawn on an [info] fill (White), as in the offline
  /// banner (FR-002 "White on Navy").
  final Color infoInverse;

  /// Primary text (Ink).
  final Color textPrimary;

  /// Secondary text on White (Slate).
  final Color textSecondary;

  /// Secondary text on Ghost or Blush (Slate Dark), where Slate misses AA
  /// contrast (FR-042, research R6).
  final Color textSecondaryOnTint;

  /// Rose status badge: Raspberry Deep on Blush (C:StatusBadge).
  final AppToneColors statusRose;

  /// Apricot (action-needed) status badge: Navy on Plumage 2.
  final AppToneColors statusApricot;

  /// Neutral status badge: Navy on Ghost.
  final AppToneColors statusNeutral;

  /// Closed status badge: Navy on Line.
  final AppToneColors statusClosed;

  /// Success status badge: Success On Tint on Success Tint (AP.2's "Kept").
  final AppToneColors statusSuccess;

  /// The five tracker step colours, Plumage 1 to 5 in order. Only the
  /// tracker components may read them (FR-003); the token scan enforces it.
  final List<Color> plumage;

  /// Skeleton fill and shimmer base (Line).
  final Color shimmerBase;

  /// Shimmer sweep highlight (Skeleton Soft).
  final Color shimmerHighlight;

  @override
  AppColorsExtension copyWith({
    Color? primary,
    LinearGradient? primaryGradient,
    Color? error,
    Color? errorSurface,
    Color? errorBorder,
    Color? success,
    Color? successSurface,
    Color? warning,
    Color? warningSurface,
    Color? info,
    Color? infoInverse,
    Color? textPrimary,
    Color? textSecondary,
    Color? textSecondaryOnTint,
    AppToneColors? statusRose,
    AppToneColors? statusApricot,
    AppToneColors? statusNeutral,
    AppToneColors? statusClosed,
    AppToneColors? statusSuccess,
    List<Color>? plumage,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AppColorsExtension(
      primary: primary ?? this.primary,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      error: error ?? this.error,
      errorSurface: errorSurface ?? this.errorSurface,
      errorBorder: errorBorder ?? this.errorBorder,
      success: success ?? this.success,
      successSurface: successSurface ?? this.successSurface,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      info: info ?? this.info,
      infoInverse: infoInverse ?? this.infoInverse,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textSecondaryOnTint: textSecondaryOnTint ?? this.textSecondaryOnTint,
      statusRose: statusRose ?? this.statusRose,
      statusApricot: statusApricot ?? this.statusApricot,
      statusNeutral: statusNeutral ?? this.statusNeutral,
      statusClosed: statusClosed ?? this.statusClosed,
      statusSuccess: statusSuccess ?? this.statusSuccess,
      plumage: plumage ?? this.plumage,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  AppColorsExtension lerp(AppColorsExtension? other, double t) {
    if (other is! AppColorsExtension) return this;
    Color c(Color a, Color b) => _lerpColor(a, b, t);
    AppToneColors tone(AppToneColors a, AppToneColors b) =>
        AppToneColors.lerp(a, b, t);
    return AppColorsExtension(
      primary: c(primary, other.primary),
      // LinearGradient.lerp only returns null when both ends are null, which
      // the non-null fields rule out; the fallback just satisfies the type.
      primaryGradient:
          LinearGradient.lerp(primaryGradient, other.primaryGradient, t) ??
          primaryGradient,
      error: c(error, other.error),
      errorSurface: c(errorSurface, other.errorSurface),
      errorBorder: c(errorBorder, other.errorBorder),
      success: c(success, other.success),
      successSurface: c(successSurface, other.successSurface),
      warning: c(warning, other.warning),
      warningSurface: c(warningSurface, other.warningSurface),
      info: c(info, other.info),
      infoInverse: c(infoInverse, other.infoInverse),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textSecondaryOnTint: c(textSecondaryOnTint, other.textSecondaryOnTint),
      statusRose: tone(statusRose, other.statusRose),
      statusApricot: tone(statusApricot, other.statusApricot),
      statusNeutral: tone(statusNeutral, other.statusNeutral),
      statusClosed: tone(statusClosed, other.statusClosed),
      statusSuccess: tone(statusSuccess, other.statusSuccess),
      // Blend step by step only when the lists line up; otherwise switch at
      // the midpoint, as ThemeExtension does for values it cannot blend.
      plumage: plumage.length == other.plumage.length
          ? [
              for (var i = 0; i < plumage.length; i++)
                c(plumage[i], other.plumage[i]),
            ]
          : (t < 0.5 ? plumage : other.plumage),
      shimmerBase: c(shimmerBase, other.shimmerBase),
      shimmerHighlight: c(shimmerHighlight, other.shimmerHighlight),
    );
  }

  // Color.lerp only returns null when both ends are null, which the
  // non-null fields rule out; the fallback just satisfies the type.
  static Color _lerpColor(Color a, Color b, double t) =>
      Color.lerp(a, b, t) ?? a;
}

/// Reads the semantic colour roles from the ambient theme.
extension AppColorsContext on BuildContext {
  /// The [AppColorsExtension] registered on the current `Theme`.
  AppColorsExtension get appColors =>
      // `AppTheme.light` always registers the extension, so null here means
      // the widget was built under a foreign theme. Failing loudly beats
      // silently drawing off-brand colours.
      Theme.of(this).extension<AppColorsExtension>()!;
}
