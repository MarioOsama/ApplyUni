import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_switch_line.dart';
import 'package:flutter/widgets.dart';

/// The two lines at the bottom of Complete your account (A.17): "Already
/// have an ApplyUni account? Link it instead" and "Not you? Use another
/// account".
class CompleteAccountFooter extends StatelessWidget {
  /// Creates the footer. A null callback disables its link.
  const CompleteAccountFooter({
    required this.onLinkInstead,
    required this.onUseAnother,
    super.key,
  });

  /// Opens Link your existing account (FR-013).
  final VoidCallback? onLinkInstead;

  /// Signs out of the provider and opens its account chooser (FR-015).
  final VoidCallback? onUseAnother;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s4,
      children: [
        AuthSwitchLine(
          prompt: l10n.completeAccountHaveAccount,
          linkLabel: l10n.completeAccountLinkInstead,
          onTap: onLinkInstead,
        ),
        AuthSwitchLine(
          prompt: l10n.completeAccountNotYou,
          linkLabel: l10n.completeAccountUseAnother,
          onTap: onUseAnother,
        ),
      ],
    );
  }
}
