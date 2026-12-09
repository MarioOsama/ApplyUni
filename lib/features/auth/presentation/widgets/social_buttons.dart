import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The Google and Apple sign-in buttons of Welcome, Create account and Sign
/// in (spec 009, A.1/A.3/A.5, FR-002).
///
/// It shows one button for each provider in [available], Apple above Google
/// and the same size, so Google stands alone where Apple isn't offered
/// (Android). The pair carries no divider or heading: the page draws its own
/// "or".
///
/// While [busyProvider] is signing in, its button shows a spinner and the
/// other is disabled; with [enabled] false (offline) both are disabled.
/// [onPressed] is called with the tapped provider. Cancelling the provider's
/// sheet is the caller's business and shows nothing.
class SocialButtons extends StatelessWidget {
  /// Creates the pair for [available], calling [onPressed] on a tap.
  const SocialButtons({
    required this.available,
    required this.onPressed,
    this.busyProvider,
    this.enabled = true,
    this.signUp = false,
    super.key,
  });

  /// The providers this phone offers (`SocialAuthService.available`).
  final List<SocialProvider> available;

  /// Called with the provider whose button was tapped.
  final ValueChanged<SocialProvider> onPressed;

  /// The provider whose sign-in is open, or null when none is.
  final SocialProvider? busyProvider;

  /// Whether the buttons can be tapped: false while offline.
  final bool enabled;

  /// Whether the labels read "Sign up with …" (Create account, A.3) rather
  /// than "Continue with …".
  final bool signUp;

  // Apple sits above Google (its guidelines never allow it less prominent).
  static const List<SocialProvider> _order = [
    SocialProvider.apple,
    SocialProvider.google,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = [
      for (final provider in _order)
        if (available.contains(provider)) provider,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, provider) in shown.indexed) ...[
          if (index > 0) SizedBox(height: AppSpacing.s10),
          AppProviderButton(
            provider: provider,
            label: signUp
                ? l10n.socialSignUpWith(provider.brandName)
                : l10n.socialContinueWith(provider.brandName),
            isLoading: busyProvider == provider,
            busyLabel: l10n.socialSigningIn(provider.brandName),
            // Disabled while any sign-in is open, and while offline. The busy
            // button keeps its colours (A.16): it takes no input anyway.
            onPressed: busyProvider == provider
                ? () {}
                : enabled && busyProvider == null
                ? () => onPressed(provider)
                : null,
          ),
        ],
      ],
    );
  }
}
