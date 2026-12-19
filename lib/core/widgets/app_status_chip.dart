import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_tone_colors.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:flutter/material.dart';

/// The look of an [AppStatusChip] (C:StatusBadge, FR-018).
///
/// Tones describe what the badge means to the student, not an API status.
/// Mapping application statuses to tones belongs to spec 007.
enum AppStatusTone {
  /// In progress: Raspberry Deep on Blush.
  rose,

  /// Action needed: Navy on Plumage 2 (apricot).
  apricot,

  /// The Saved tag: Navy on Ghost, a size smaller than the others.
  neutral,

  /// A closed application: Navy on Line, with a leading "ban" icon.
  closed,

  /// Success On Tint (a darkened Success, 4.5:1) on Success Tint, the small
  /// badge's size: AP.2's "Kept" tag
  /// (Maro 2026-11-12).
  success,

  /// Raspberry Deep on Blush, the small badge's size: AP.2's "Removed" tag
  /// (Maro 2026-11-12). [rose] draws the same colours one size larger.
  roseSmall,
}

/// A small, non-interactive status badge (C:StatusBadge, FR-018).
///
/// It sizes itself to its [label], and the label stays on one line: under
/// a narrow width it ends in an ellipsis instead of wrapping, so a badge
/// never grows into a block. The design height is a minimum, so a large
/// text scale grows the badge instead of clipping its text (research R4).
class AppStatusChip extends StatelessWidget {
  /// Creates a badge showing [label] in [tone].
  ///
  /// [label] is shown as passed; it usually comes from `context.l10n`.
  const AppStatusChip({required this.label, required this.tone, super.key});

  /// The status text, shown on one line.
  final String label;

  /// The badge's colours, size and, for [AppStatusTone.closed], its icon.
  final AppStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(context.appColors);
    final style = _textStyle(context.appText).copyWith(
      color: colors.foreground,
    );
    final (minHeight, borderRadius, paddingX) = switch (tone) {
      AppStatusTone.rose || AppStatusTone.apricot => (
        AppSizes.badgeHeight,
        AppRadii.badgeBorder,
        AppSpacing.s10,
      ),
      AppStatusTone.neutral ||
      AppStatusTone.success ||
      AppStatusTone.roseSmall => (
        AppSizes.badgeSmallHeight,
        AppRadii.badgeSmallBorder,
        AppSpacing.s8,
      ),
      AppStatusTone.closed => (
        AppSizes.badgeClosedHeight,
        AppRadii.tagBorder,
        AppSpacing.s12,
      ),
    };

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: borderRadius,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: paddingX),
          // `min` keeps the badge as wide as its content; the Flexible label
          // then takes only the width that is left and ellipsizes there.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (tone == AppStatusTone.closed) ...[
                // Decorative: the label already says "closed", so the icon
                // has no semantic label and screen readers skip it.
                Icon(
                  AppIcons.ban,
                  // The export draws it at 14; inlineTiny (15) is the
                  // nearest icon token.
                  size: AppIconSizes.inlineTiny,
                  color: colors.foreground,
                ),
                SizedBox(width: AppSpacing.s6),
              ],
              Flexible(
                child: ContentText(
                  label,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppToneColors _colors(AppColorsExtension colors) => switch (tone) {
    AppStatusTone.rose => colors.statusRose,
    AppStatusTone.apricot => colors.statusApricot,
    AppStatusTone.neutral => colors.statusNeutral,
    AppStatusTone.closed => colors.statusClosed,
    AppStatusTone.success => colors.statusSuccess,
    AppStatusTone.roseSmall => colors.statusRose,
  };

  TextStyle _textStyle(AppTextStyles text) => switch (tone) {
    AppStatusTone.rose || AppStatusTone.apricot => text.badge,
    AppStatusTone.neutral ||
    AppStatusTone.success ||
    AppStatusTone.roseSmall => text.badgeSmall,
    // T030 names no style for closed; the export's 13 / 700 is the tag
    // style.
    AppStatusTone.closed => text.tag,
  };
}
