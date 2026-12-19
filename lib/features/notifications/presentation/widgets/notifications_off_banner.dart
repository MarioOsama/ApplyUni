import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// N.7: the banner above the notifications list while the phone doesn't let
/// the app show notifications (spec 008 US4, FR-020).
///
/// A Ghost card with a Line border, a bell-off icon, a bold title and a line
/// of text, and a "Turn on" link under them. [onTurnOn] is the link: the
/// cubit asks the system, or opens the app's page in Settings when the system
/// won't ask again.
///
/// `AppBanner` can't draw it: its cards put the title in the paragraph, have
/// no action, and are read as one item, which would swallow the link. So the
/// card is drawn here from the same tokens as `AppBanner.info`; the title and
/// text are one item for a screen reader, and the link stays its own button
/// with a 48 tap target (decision 24).
class NotificationsOffBanner extends StatelessWidget {
  /// Creates the banner.
  const NotificationsOffBanner({required this.onTurnOn, super.key});

  /// "Turn on".
  final VoidCallback onTurnOn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s14,
      ),
      decoration: BoxDecoration(
        color: AppColors.ghost,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        borderRadius: AppRadii.cardBorder,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Decorative: the title says what the icon hints at.
          Padding(
            padding: EdgeInsetsDirectional.only(top: AppSpacing.s2),
            child: Icon(
              AppIcons.bellOff,
              size: AppIconSizes.rowLarge,
              color: AppColors.navy,
            ),
          ),
          SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.notificationsOffTitle,
                        style: text.bodyStrong.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.notificationsOffBody,
                        style: text.bodySmall.copyWith(color: AppColors.navy),
                      ),
                    ],
                  ),
                ),
                AppTextLink(
                  label: l10n.notificationsOffAction,
                  onTap: onTurnOn,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
