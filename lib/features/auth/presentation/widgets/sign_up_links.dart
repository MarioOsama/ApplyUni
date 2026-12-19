import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_switch_line.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/consent_line.dart';
import 'package:flutter/widgets.dart';

/// The links under the provider buttons of Create account (A.3): the consent
/// line, "Already have an account? Sign in", then "Not ready? Continue as
/// guest".
class SignUpLinks extends StatelessWidget {
  /// Creates the links.
  const SignUpLinks({
    required this.onTerms,
    required this.onPrivacy,
    required this.linkFailed,
    required this.onContinueAsGuest,
    required this.onSignIn,
    super.key,
  });

  /// Opens the Terms.
  final VoidCallback onTerms;

  /// Opens the Privacy Policy.
  final VoidCallback onPrivacy;

  /// Whether the last Terms or Privacy link failed to open.
  final bool linkFailed;

  /// "Continue as guest" (FR-030).
  final VoidCallback onContinueAsGuest;

  /// Opens Sign in.
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        ConsentLine(
          onTerms: onTerms,
          onPrivacy: onPrivacy,
          linkFailed: linkFailed,
        ),
        AuthSwitchLine(
          prompt: l10n.signUpHaveAccount,
          linkLabel: l10n.signUpSignInLink,
          onTap: onSignIn,
        ),
        AuthSwitchLine(
          prompt: l10n.signUpNotReady,
          linkLabel: l10n.authContinueAsGuest,
          onTap: onContinueAsGuest,
          quiet: true,
        ),
      ],
    );
  }
}
