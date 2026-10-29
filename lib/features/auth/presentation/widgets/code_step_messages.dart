import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_state.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/recovery_error_message.dart';
import 'package:flutter/material.dart';

/// The message under the code step's resend line (A.7): the error banner
/// (FR-008, FR-034), with Retry when the code was kept, or the new-code
/// confirmation after a resend (FR-009). Each is announced as it appears.
class CodeStepMessages extends StatelessWidget {
  /// Creates the message for [state]; [onRetry] checks the code again.
  const CodeStepMessages({
    required this.state,
    required this.onRetry,
    super.key,
  });

  /// The flow's state.
  final PasswordRecoveryState state;

  /// Checks the same code again.
  final VoidCallback onRetry;

  /// Errors that refused the code: the boxes clear and the student types or
  /// requests another, so there is nothing to retry.
  static const Set<RecoveryError> codeRefused = {
    RecoveryError.codeInvalid,
    RecoveryError.codeExpired,
    RecoveryError.codeAttemptsExceeded,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = state.error;
    if (error != null) {
      // Offline, a timeout or a limit decided nothing about the code: it
      // stays, and Retry checks it again (Maro, 2026-10-28).
      final canRetry = !codeRefused.contains(error) && state.code.isValid;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          Semantics(
            liveRegion: true,
            child: AppBanner.error(body: recoveryErrorMessage(error, l10n)),
          ),
          if (canRetry)
            Center(
              child: AppTextLink(label: l10n.actionRetry, onTap: onRetry),
            ),
        ],
      );
    }
    if (state.notice == RecoveryNotice.newCodeSent) {
      // A short note until spec 004's snackbar exists (T037).
      return Semantics(
        liveRegion: true,
        child: AppBanner.tint(
          body: l10n.resetNewCodeSent,
          icon: AppIcons.check,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
