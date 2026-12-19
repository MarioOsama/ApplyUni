import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_state.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:formz/formz.dart';

/// Sign in's error line and button (A.5, FR-013, FR-044).
///
/// The one error message sits above the button and is announced when it
/// appears. While a request runs the button shows its spinner; during the
/// 30-second wait it is disabled and counts down, and the count is
/// announced through a live region.
class SignInSubmit extends StatelessWidget {
  /// Creates the error line and the button for [state].
  const SignInSubmit({required this.state, required this.onSubmit, super.key});

  /// The form's state.
  final SignInState state;

  /// Sends the form; null disables the button.
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = state.error;
    final wait = state.waitRemaining;
    // Whole seconds, rounded up, so the count never shows 0 while waiting.
    final seconds = wait == null
        ? null
        : (wait.inMilliseconds / Duration.millisecondsPerSecond).ceil();

    final button = AppButton.primary(
      label: seconds == null
          ? l10n.signInButton
          : l10n.signInWaitCountdown(seconds),
      isLoading: state.status.isInProgress,
      onPressed: seconds == null ? onSubmit : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              _messageOf(error, l10n),
              style: context.appText.message.copyWith(
                color: context.appColors.error,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.s10),
        ],
        // Always wrapped, so the button keeps its place in the tree (and its
        // focus) when the wait starts.
        Semantics(liveRegion: seconds != null, child: button),
      ],
    );
  }

  static String _messageOf(SignInError error, AppLocalizations l10n) =>
      switch (error) {
        SignInError.invalidCredentials => l10n.signInInvalidCredentials,
        SignInError.tooManyAttempts => l10n.signInTooManyAttempts,
        SignInError.offline => l10n.errorNetwork,
        SignInError.timeout => l10n.errorTimeout,
        SignInError.server => l10n.errorServer,
        SignInError.unknown => l10n.errorUnknown,
      };
}
