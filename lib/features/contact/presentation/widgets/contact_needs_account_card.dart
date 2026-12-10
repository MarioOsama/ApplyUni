import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// CT.9's card, which takes Send's place after a guest's message was
/// refused: "Sign in to send your message" with Sign in and Create an
/// account side by side (spec 009 FR-052a), or one under the other when a
/// label would not fit on one line.
class ContactNeedsAccountCard extends StatelessWidget {
  /// Creates the card.
  const ContactNeedsAccountCard({
    required this.onSignIn,
    required this.onCreateAccount,
    super.key,
  });

  /// Called by "Sign in".
  final VoidCallback onSignIn;

  /// Called by "Create an account".
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          Row(
            spacing: AppSpacing.s12,
            children: [
              IconBubble(
                icon: AppIcons.circleUser,
                size: AppSizes.iconBubble,
                iconSize: AppIconSizes.rowLarge,
                background: AppColors.blush,
                iconColor: AppColors.raspberry,
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.contactNeedsAccountTitle,
                    style: context.appText.rowTitle.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final signIn = AppButton.primary(
                label: l10n.guestPromptSignIn,
                onPressed: onSignIn,
              );
              final create = AppButton.outline(
                label: l10n.accountPromptCreateAccount,
                onPressed: onCreateAccount,
              );
              // Side by side as drawn, unless either label would wrap in
              // its half of the row (a longer language or a larger text
              // scale): then one under the other, Sign in first.
              final half = (constraints.maxWidth - AppSpacing.s10) / 2;
              final sideBySide =
                  signIn.singleLineWidth(context) <= half &&
                  create.singleLineWidth(context) <= half;
              if (!sideBySide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s10,
                  children: [signIn, create],
                );
              }
              return Row(
                spacing: AppSpacing.s10,
                children: [
                  Expanded(child: signIn),
                  Expanded(child: create),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
