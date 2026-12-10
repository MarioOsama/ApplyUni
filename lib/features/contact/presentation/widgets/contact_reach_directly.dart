import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// "Or reach us directly" (CT.1 to CT.9): WhatsApp, Call and Email side by
/// side, each opening the matching app (spec 009 US8).
///
/// The page shows it only when it has all three actions, so no button is
/// ever drawn that does nothing.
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
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: AppButton.outline(
                label: l10n.reachUsWhatsApp,
                icon: AppIcons.messageCircle,
                onPressed: onWhatsApp,
              ),
            ),
            Expanded(
              child: AppButton.outline(
                label: l10n.contactDirectCall,
                icon: AppIcons.phone,
                onPressed: onCall,
              ),
            ),
            Expanded(
              child: AppButton.outline(
                label: l10n.contactDirectEmail,
                icon: AppIcons.mail,
                onPressed: onEmail,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
