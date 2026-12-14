import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_state.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:formz/formz.dart';

/// Complete your account's message and button (A.17, A.18).
///
/// A problem that isn't about one field sits above the button and is
/// announced when it appears. Once the provider's token expired the button
/// becomes the provider's own "Continue with Google" (the spec's "Waiting too
/// long"): it asks the provider again and then sends the form, which is
/// kept.
///
/// While a request runs, Continue shows its spinner; while the provider's
/// sheet is open, the provider's button does. Neither takes taps then.
class CompleteAccountSubmit extends StatelessWidget {
  /// Creates the message and button for [state].
  const CompleteAccountSubmit({
    required this.state,
    required this.onSubmit,
    required this.onContinueWithProvider,
    super.key,
  });

  /// The form's state.
  final CompleteAccountState state;

  /// Sends the form; null disables Continue.
  final VoidCallback? onSubmit;

  /// Asks the provider again after the token expired; null disables it.
  final VoidCallback? onContinueWithProvider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = state.provider.brandName;
    final message = state.expired
        ? l10n.socialExpired(brand)
        : switch (state.generalError) {
            final error? => messageOf(error, brand, l10n),
            null => null,
          };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (message != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: context.appText.message.copyWith(
                color: context.appColors.error,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.s10),
        ],
        if (state.expired)
          AppProviderButton(
            provider: state.provider,
            label: l10n.socialContinueWith(brand),
            busyLabel: l10n.socialSigningIn(brand),
            isLoading: state.switching,
            onPressed: onContinueWithProvider,
          )
        else
          AppButton.primary(
            label: l10n.completeAccountContinue,
            isLoading: state.status.isInProgress,
            onPressed: onSubmit,
          ),
      ],
    );
  }

  /// The message for [error]; [brand] is "Google" or "Apple".
  static String messageOf(
    CompleteAccountError error,
    String brand,
    AppLocalizations l10n,
  ) => switch (error) {
    CompleteAccountError.offline => l10n.errorNetwork,
    CompleteAccountError.timeout => l10n.errorTimeout,
    CompleteAccountError.server => l10n.errorServer,
    CompleteAccountError.unknown => l10n.errorUnknown,
    CompleteAccountError.rejected => l10n.signUpGeneralError,
    CompleteAccountError.providerFailed => l10n.socialFailed(brand),
  };
}
