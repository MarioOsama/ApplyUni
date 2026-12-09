import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_state.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:formz/formz.dart';

/// Create account's error line and button (A.3, FR-034).
///
/// A problem that isn't about one field sits above the button and is
/// announced when it appears. While the request runs the button shows its
/// spinner and takes no taps.
class SignUpSubmit extends StatelessWidget {
  /// Creates the error line and the button for [state].
  const SignUpSubmit({required this.state, required this.onSubmit, super.key});

  /// The form's state.
  final SignUpState state;

  /// Sends the form; null disables the button.
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = state.generalError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              messageOf(error, l10n),
              style: context.appText.message.copyWith(
                color: context.appColors.error,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.s10),
        ],
        AppButton.primary(
          label: l10n.signUpButton,
          isLoading: state.status.isInProgress,
          onPressed: onSubmit,
        ),
      ],
    );
  }

  /// The message for [error].
  static String messageOf(SignUpError error, AppLocalizations l10n) =>
      switch (error) {
        SignUpError.offline => l10n.errorNetwork,
        SignUpError.timeout => l10n.errorTimeout,
        SignUpError.server => l10n.errorServer,
        SignUpError.unknown => l10n.errorUnknown,
        SignUpError.rejected => l10n.signUpGeneralError,
      };
}
