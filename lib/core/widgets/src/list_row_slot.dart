import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_list_row_parts.dart';
import 'package:apply_uni_app/core/widgets/src/badge_ellipsis_floor.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/logo_tile.dart';
import 'package:flutter/material.dart';

/// Draws one `AppListRow` option: the leading before the title, or the
/// trailing at the end (C:ListRow).
///
/// Split out of `app_list_row.dart` to keep that file within the size
/// limit; only the row uses it.
class ListRowSlot extends StatelessWidget {
  /// Draws [option] before the title; [accent] turns an icon Raspberry
  /// Deep.
  const ListRowSlot.leading(
    AppRowLeading option, {
    bool accent = false,
    super.key,
  }) : _leading = option,
       _trailing = null,
       _accent = accent;

  /// Draws [option] at the end of the row.
  const ListRowSlot.trailing(AppRowTrailing option, {super.key})
    : _leading = null,
      _trailing = option,
      _accent = false;

  final AppRowLeading? _leading;
  final AppRowTrailing? _trailing;
  final bool _accent;

  @override
  Widget build(BuildContext context) {
    final leading = _leading;
    if (leading != null) return _buildLeading(leading);
    final trailing = _trailing;
    if (trailing != null) return _buildTrailing(context, trailing);
    return const SizedBox.shrink();
  }

  Widget _buildLeading(AppRowLeading leading) {
    return switch (leading) {
      AppRowLogoLeading(:final image, :final semanticLabel) => LogoTile(
        image: image,
        semanticLabel: semanticLabel,
        size: AppSizes.logoRow,
        radius: AppRadii.logo,
      ),
      // Decorative: the title says what the row is (FR-044).
      AppRowIconLeading(:final icon) => Icon(
        icon,
        size: AppIconSizes.rowLarge,
        color: _accent ? AppColors.raspberryDeep : AppColors.navy,
      ),
      // As A.11 draws it; the bubble is decorative by itself.
      AppRowBubbleLeading(:final icon) => IconBubble(
        icon: icon,
        size: AppSizes.iconBubble,
        iconSize: AppIconSizes.rowLarge,
        background: AppColors.blush,
        iconColor: AppColors.raspberryDeep,
      ),
      // D.2 and D.3: the bubble's colours on a rounded square.
      AppRowTileLeading(:final icon) => IconBubble(
        icon: icon,
        size: AppSizes.iconBubble,
        iconSize: AppIconSizes.rowLarge,
        background: AppColors.blush,
        iconColor: AppColors.raspberryDeep,
        borderRadius: AppRadii.bubbleBorder,
      ),
      // The bubble excludes itself from semantics, so the checked state is
      // set outside it; it merges into the row's node.
      AppRowCheckboxLeading(:final checked) => Semantics(
        checked: checked,
        child: checked
            ? IconBubble(
                icon: AppIcons.check,
                size: AppSizes.checkbox,
                iconSize: AppIconSizes.inlineSmall,
                background: AppColors.navy,
                iconColor: AppColors.white,
                borderRadius: AppRadii.tagBorder,
              )
            : SizedBox.square(
                dimension: AppSizes.checkbox,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.control,
                      width: AppStrokes.checkbox,
                    ),
                    borderRadius: AppRadii.tagBorder,
                  ),
                ),
              ),
      ),
      AppRowNoLeading() => const SizedBox.shrink(),
    };
  }

  Widget _buildTrailing(BuildContext context, AppRowTrailing trailing) {
    final text = context.appText;
    final colors = context.appColors;
    return switch (trailing) {
      // Mirrors in Arabic: AppIcons.chevronRight matches text direction.
      AppRowChevronTrailing() => Icon(
        AppIcons.chevronRight,
        size: AppIconSizes.row,
        color: colors.textSecondary,
      ),
      // G.7: 14 / 400 slate, the chevron after it, the frame's 14 apart.
      AppRowValueTrailing(:final value) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              value,
              style: text.bodyNote.copyWith(color: colors.textSecondary),
            ),
          ),
          SizedBox(width: AppSpacing.s14),
          Icon(
            AppIcons.chevronRight,
            size: AppIconSizes.row,
            color: colors.textSecondary,
          ),
        ],
      ),
      AppRowExternalTrailing() => Icon(
        AppIcons.externalLink,
        size: AppIconSizes.row,
        color: colors.textSecondary,
        semanticLabel: context.l10n.settingsExternalLinkLabel,
      ),
      AppRowInAppBrowserTrailing() => Icon(
        AppIcons.externalLink,
        size: AppIconSizes.row,
        color: colors.textSecondary,
        semanticLabel: context.l10n.settingsInAppBrowserLinkLabel,
      ),
      // PR.1: Notifications "On ↗", and "Off" in Raspberry Deep, bold.
      AppRowExternalValueTrailing(:final value, :final alert) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              value,
              style: alert
                  ? text.bodyNote.copyWith(
                      color: AppColors.raspberryDeep,
                      fontWeight: AppFontWeights.bold,
                    )
                  : text.bodyNote.copyWith(color: colors.textSecondary),
            ),
          ),
          SizedBox(width: AppSpacing.s14),
          Icon(
            AppIcons.externalLink,
            size: AppIconSizes.row,
            color: colors.textSecondary,
            semanticLabel: context.l10n.settingsExternalLinkLabel,
          ),
        ],
      ),
      AppRowNoteTrailing(:final value) => Text(
        value,
        style: text.bodyNote.copyWith(color: colors.textSecondary),
      ),
      AppRowCheckTrailing() => IconBubble(
        icon: AppIcons.check,
        size: AppSizes.trailingCheck,
        iconSize: AppIconSizes.inlineTiny,
        background: AppColors.navy,
        iconColor: AppColors.white,
      ),
      AppRowDoneTrailing() => Icon(
        AppIcons.circleCheck,
        size: AppIconSizes.row,
        color: AppColors.success,
      ),
      // Not ellipsized: a cut fee would misstate it. It wraps between its
      // words instead (ListRowBody keeps its longest word whole).
      AppRowPriceTrailing(:final price) => Text(
        ltr(price),
        style: text.statValueSmall,
      ),
      AppRowHeartTrailing() => Icon(
        AppIcons.heart,
        size: AppIconSizes.rowLarge,
        color: colors.primary,
        semanticLabel: context.l10n.actionSave,
      ),
      AppRowBadgeTrailing(:final label) => _Badge(label: label),
      // The export's 13 / 700 is the tag style.
      AppRowAddedTrailing(:final label) => Text(
        label,
        style: text.tag.copyWith(color: colors.success),
      ),
      AppRowNoTrailing() => const SizedBox.shrink(),
    };
  }
}

/// The trailing badge: Raspberry Deep on Blush, one line.
///
/// It ellipsizes when the row is short of room, but never below its
/// padding plus one "…", which it then shows (Maro 2026-10-26):
/// [BadgeEllipsisFloor] reports that as its minimum intrinsic width, the
/// floor `ListRowBody` never squeezes a trailing under. Below it the badge
/// would be a blank Blush sliver.
class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tone = context.appColors.statusRose;
    final style = context.appText.badgeSmall.copyWith(color: tone.foreground);
    return ConstrainedBox(
      // A minimum, so a large text scale grows the badge (research R4).
      constraints: BoxConstraints(minHeight: AppSizes.badgeSmallHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: AppRadii.badgeSmallBorder,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                // Inside the Padding, so the badge's floor is the padding plus
                // the "…" this reports.
                child: BadgeEllipsisFloor(
                  label: label,
                  style: style,
                  textDirection: contentDirection(label),
                  child: ContentText(
                    label,
                    style: style,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
