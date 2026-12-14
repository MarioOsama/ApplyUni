import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_state.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:formz/formz.dart';

/// The message and the button of Link account and Link your existing
/// account (A.19, A.20, A.23).
///
/// A problem that isn't about the password sits in a banner above the button
/// and is announced when it appears. Once the provider's token expired the
/// button becomes the provider's own "Continue with Google" (the spec's
/// "Waiting too long"): it asks the provider again and then sends the form,
/// which is kept. During the sign-in's 30-second wait the button is
/// disabled and counts down, announced through a live region.
class LinkSubmit extends StatelessWidget {
  /// Creates the message and button for [state].
  const LinkSubmit({
    required this.state,
    required this.onSubmit,
    required this.onContinueWithProvider,
    super.key,
  });

  /// The form's state.
  final LinkAccountState state;

  /// Sends the form; null disables the button.
  final VoidCallback? onSubmit;

  /// Asks the provider again after the token expired; null disables it.
  final VoidCallback? onContinueWithProvider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = state.provider.brandName;
    final message = state.expired
        ? l10n.socialExpired(brand)
        : switch (state.error) {
            final error? => messageOf(error, state, l10n),
            null => null,
          };
    final wait = state.waitRemaining;
    // Whole seconds, rounded up, so the count never shows 0 while waiting.
    final seconds = wait == null
        ? null
        : (wait.inMilliseconds / Duration.millisecondsPerSecond).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        if (message != null)
          Semantics(
            liveRegion: true,
            label: message,
            // The label above is the announcement; the banner's own text
            // would be read a second time.
            child: ExcludeSemantics(child: AppBanner.error(body: message)),
          ),
        if (state.expired)
          AppProviderButton(
            provider: state.provider,
            label: l10n.socialContinueWith(brand),
            busyLabel: l10n.socialSigningIn(brand),
            isLoading: state.switching,
            onPressed: onContinueWithProvider,
          )
        else
          // Always wrapped, so the button keeps its place in the tree (and
          // its focus) when the wait starts.
          Semantics(
            liveRegion: seconds != null,
            child: AppButton.primary(
              label: seconds == null
                  ? l10n.linkAccountButton
                  : l10n.signInWaitCountdown(seconds),
              isLoading: state.status.isInProgress,
              onPressed: seconds == null && state.canSubmit ? onSubmit : null,
            ),
          ),
      ],
    );
  }

  /// The message for [error] on [state]'s provider.
  static String messageOf(
    LinkError error,
    LinkAccountState state,
    AppLocalizations l10n,
  ) => switch (error) {
    LinkError.offline => l10n.errorNetwork,
    LinkError.timeout => l10n.errorTimeout,
    LinkError.linkedElsewhere => switch (state.provider) {
      SocialProvider.apple => l10n.socialLinkedElsewhereApple,
      SocialProvider.google => l10n.socialLinkedElsewhereGoogle,
    },
    LinkError.providerFailed => l10n.socialFailed(state.provider.brandName),
    LinkError.general => l10n.linkAccountGeneralError,
  };
}
