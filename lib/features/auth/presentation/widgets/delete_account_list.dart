import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/app_card.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:flutter/material.dart';

/// "What gets deleted" on AD.1: a card listing what the deletion removes,
/// then the note about applications already sent (spec 009, FR-025).
///
/// The list is a placeholder until the backend confirms what deletion removes
/// (the account-deletion README's open question).
class DeleteAccountList extends StatelessWidget {
  /// Creates the list.
  const DeleteAccountList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final items = [
      (AppIcons.userX, l10n.deleteAccountItemProfile),
      (AppIcons.fileText, l10n.deleteAccountItemApplications),
      (AppIcons.heart, l10n.deleteAccountItemSaved),
      (AppIcons.folderOpen, l10n.deleteAccountItemDocuments),
      (AppIcons.bell, l10n.deleteAccountItemNotifications),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        AppCard(
          large: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s4,
            children: [
              Text(
                l10n.deleteAccountListTitle,
                style: text.label.copyWith(
                  color: AppColors.slate,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
              for (final (icon, label) in items)
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    vertical: AppSpacing.s10,
                  ),
                  child: Row(
                    spacing: AppSpacing.s12,
                    children: [
                      IconBubble(
                        icon: icon,
                        size: AppSizes.listItemBubble,
                        iconSize: AppIconSizes.inline,
                        background: AppColors.blush,
                        iconColor: AppColors.raspberryDeep,
                      ),
                      Expanded(
                        child: Text(
                          label,
                          style: text.fieldTileLabel.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s8,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(top: AppSpacing.s2),
              child: ExcludeSemantics(
                child: Icon(
                  AppIcons.info,
                  size: AppIconSizes.inlineSmall,
                  color: AppColors.slate,
                ),
              ),
            ),
            Expanded(
              child: Text(
                l10n.deleteAccountSentNote,
                style: text.bodySmall.copyWith(color: AppColors.slate),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
