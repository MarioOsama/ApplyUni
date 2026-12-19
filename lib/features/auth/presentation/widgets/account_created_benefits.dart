import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// Account created's card of what the account is for (A.4): save, apply
/// and track, each with its Ghost icon bubble.
///
/// The rows are read, not tapped. Their text sizes (16 bold over 14) are
/// A.4's own, so they aren't `AppListRow`s (15 over 13).
class AccountCreatedBenefits extends StatelessWidget {
  /// Creates the card.
  const AccountCreatedBenefits({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      (
        AppIcons.heart,
        l10n.accountCreatedSaveTitle,
        l10n.accountCreatedSaveBody,
      ),
      (
        AppIcons.send,
        l10n.accountCreatedApplyTitle,
        l10n.accountCreatedApplyBody,
      ),
      (
        AppIcons.listChecks,
        l10n.accountCreatedTrackTitle,
        l10n.accountCreatedTrackBody,
      ),
    ];
    return AppCard(
      large: true,
      padding: EdgeInsetsDirectional.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (icon, title, body)) in rows.indexed)
            _BenefitRow(
              icon: icon,
              title: title,
              body: body,
              divider: index > 0,
            ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.title,
    required this.body,
    required this.divider,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? Border(
                top: BorderSide(
                  color: AppColors.line,
                  width: AppStrokes.hairline,
                ),
              )
            : null,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s14,
        ),
        // One item for a screen reader: the title, then its line.
        child: MergeSemantics(
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              Container(
                width: AppSizes.iconBubble,
                height: AppSizes.iconBubble,
                decoration: const BoxDecoration(
                  color: AppColors.ghost,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: AppIconSizes.bubble,
                  color: AppColors.navy,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.bodyStrong.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      body,
                      style: text.bodyNote.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
