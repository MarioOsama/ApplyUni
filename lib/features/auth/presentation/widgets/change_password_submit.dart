import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/change_password_state.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Change password's error banner and "Update password" button (A.15).
///
/// A wrong current password and a refused new one show under their
/// fields, so the banner above the button carries only the other errors,
/// as on the reset steps (A.6–A.8). While a request runs the button shows
/// its spinner; during the 30 s wait it is disabled and counts down, and
/// the count is announced through a live region (FR-024a).
class ChangePasswordSubmit extends StatelessWidget {
  /// Creates the banner and the button for [state].
  const ChangePasswordSubmit({
    required this.state,
    required this.onSubmit,
    super.key,
  });

  /// The form's state.
  final ChangePasswordState state;

  /// Sends the form.
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = switch (state.error) {
      // Shown under the fields instead.
      ChangePasswordError.wrongCurrent ||
      ChangePasswordError.passwordRejected ||
      null => null,
      final error => messageOf(error, l10n),
    };
    final wait = state.waitRemaining;
    // Whole seconds, rounded up, so the count never shows 0 while waiting.
    final seconds = wait == null
        ? null
        : (wait.inMilliseconds / Duration.millisecondsPerSecond).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          Semantics(
            liveRegion: true,
            child: AppBanner.error(body: error),
          ),
          SizedBox(height: AppSpacing.s14),
        ],
        // Always wrapped, so the button keeps its place in the tree (and its
        // focus) when the wait starts.
        Semantics(
          liveRegion: seconds != null,
          child: AppButton.primary(
            label: seconds == null
                ? l10n.changePasswordButton
                : l10n.changePasswordWaitCountdown(seconds),
            isLoading: state.isBusy,
            onPressed: seconds == null ? onSubmit : null,
          ),
        ),
      ],
    );
  }

  /// The message for [error] (FR-021, FR-022, FR-034).
  static String messageOf(ChangePasswordError error, AppLocalizations l10n) =>
      switch (error) {
        ChangePasswordError.wrongCurrent => l10n.errorCurrentPasswordWrong,
        ChangePasswordError.passwordRejected => l10n.errorFieldRejected,
        ChangePasswordError.tooManyAttempts => l10n.signInTooManyAttempts,
        ChangePasswordError.offline => l10n.errorNetwork,
        ChangePasswordError.timeout => l10n.errorTimeout,
        ChangePasswordError.server => l10n.errorServer,
        ChangePasswordError.unknown => l10n.errorUnknown,
      };
}
