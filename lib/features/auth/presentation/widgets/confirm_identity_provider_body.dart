import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_state.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/delete_account_header.dart';
import 'package:flutter/material.dart';

/// Confirm it's you with a provider: AD.5 for an account made through
/// Google or Apple, and AD.5b ("One more step") for a password account this
/// phone knows is linked to Apple (spec 009, US4).
///
/// The student taps "Continue with {provider}" and the provider's own sheet
/// opens. A sheet that is closed changes nothing here; a different account
/// than the one the student uses shows a banner (US4 5a); a failure shows
/// AD.7's. The button is disabled while the phone is offline ([online]) and
/// shows its spinner while the sheet or the request is open.
class ConfirmIdentityProviderBody extends StatelessWidget {
  /// Creates the body for [state], signing in with [provider].
  const ConfirmIdentityProviderBody({
    required this.state,
    required this.provider,
    required this.online,
    required this.onContinue,
    super.key,
  });

  /// The cubit's state.
  final DeleteAccountState state;

  /// The provider whose sheet the button opens.
  final SocialProvider provider;

  /// Whether the phone has a network.
  final bool online;

  /// Opens the provider's sheet.
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = provider.brandName;
    final oneMoreStep = state.appleStep;
    final banner = switch (state.error) {
      DeleteAccountError.wrongAccount => l10n.deleteAccountWrongProvider(brand),
      DeleteAccountError.failed => l10n.deleteAccountFailed,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        DeleteAccountHeader(
          icon: AppIcons.shieldCheck,
          title: oneMoreStep
              ? l10n.deleteAccountAppleStepTitle
              : l10n.deleteAccountConfirmTitle,
          body: oneMoreStep
              ? l10n.deleteAccountAppleStepBody
              : l10n.deleteAccountProviderBody(brand),
        ),
        if (banner != null)
          Semantics(
            liveRegion: true,
            child: AppBanner.error(body: banner),
          ),
        AppProviderButton(
          provider: provider,
          label: l10n.socialContinueWith(brand),
          isLoading: state.isBusy,
          busyLabel: l10n.socialSigningIn(brand),
          onPressed: online && !state.isBusy ? onContinue : null,
        ),
        if (oneMoreStep)
          Text(
            l10n.deleteAccountAppleStepNote,
            style: context.appText.bodySmall.copyWith(color: AppColors.slate),
          ),
      ],
    );
  }
}
