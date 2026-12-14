import 'dart:math' as math;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// "Or reach us directly" (CT.1 to CT.9): WhatsApp, Call and Email side by
/// side, each opening the matching app (spec 009 US8).
///
/// The page shows it only when it has all three actions, so no button is
/// ever drawn that does nothing. The buttons sit side by side when every
/// label fits on one line, and stack when not (Cairo's "WhatsApp" does not
/// fit a third of the narrowest phones, nor of a large text scale).
class ContactReachDirectly extends StatelessWidget {
  /// Creates the block.
  const ContactReachDirectly({
    required this.onWhatsApp,
    required this.onCall,
    required this.onEmail,
    super.key,
  });

  /// Opens WhatsApp.
  final VoidCallback onWhatsApp;

  /// Opens the phone app.
  final VoidCallback onCall;

  /// Opens the mail app.
  final VoidCallback onEmail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final buttons = [
      AppButton.outline(
        label: l10n.reachUsWhatsApp,
        icon: AppIcons.messageCircle,
        onPressed: onWhatsApp,
      ),
      AppButton.outline(
        label: l10n.contactDirectCall,
        icon: AppIcons.phone,
        onPressed: onCall,
      ),
      AppButton.outline(
        label: l10n.contactDirectEmail,
        icon: AppIcons.mail,
        onPressed: onEmail,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.contactReachDirectly,
            style: context.appText.label.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            // Side by side only while every label fits on one line in its
            // third (the icon and its gap included); otherwise one under
            // another, so "WhatsApp" never breaks inside the word.
            final third = (constraints.maxWidth - 2 * AppSpacing.s8) / 3;
            final needed = [
              for (final button in buttons)
                button.singleLineWidth(context) +
                    AppIconSizes.row +
                    AppSpacing.s8,
            ].reduce(math.max);
            if (needed > third) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s8,
                children: [for (final button in buttons) button],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s8,
              children: [for (final button in buttons) Expanded(child: button)],
            );
          },
        ),
      ],
    );
  }
}
