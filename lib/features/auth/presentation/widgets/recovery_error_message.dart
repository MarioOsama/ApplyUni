import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_state.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';

/// The message the reset flow shows for [error] (FR-008, FR-034).
///
/// One place for every step, so a code rejected by the reset on A.8 reads
/// the same as on A.7.
String recoveryErrorMessage(RecoveryError error, AppLocalizations l10n) =>
    switch (error) {
      RecoveryError.offline => l10n.errorNetwork,
      RecoveryError.timeout => l10n.errorTimeout,
      RecoveryError.server => l10n.errorServer,
      RecoveryError.unknown => l10n.errorUnknown,
      RecoveryError.codeInvalid => l10n.resetCodeWrong,
      RecoveryError.codeExpired => l10n.resetCodeExpired,
      RecoveryError.codeAttemptsExceeded => l10n.resetCodeTooMany,
      RecoveryError.passwordRejected => l10n.errorFieldRejected,
      RecoveryError.tooManyAttempts => l10n.signInTooManyAttempts,
    };
