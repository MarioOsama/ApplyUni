import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_state.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'password_recovery_event.freezed.dart';

/// What the reset flow's pages report (data-model §7).
@Freezed(toStringOverride: false)
sealed class PasswordRecoveryEvent with _$PasswordRecoveryEvent {
  /// The email on A.6 changed to [email].
  const factory PasswordRecoveryEvent.emailChanged(String email) = EmailChanged;

  /// The student left [field]: its message may show from now on.
  const factory PasswordRecoveryEvent.fieldLeft(RecoveryField field) =
      FieldLeft;

  /// "Send code" on A.6.
  const factory PasswordRecoveryEvent.emailSubmitted() = EmailSubmitted;

  /// The code boxes on A.7 now hold [code].
  const factory PasswordRecoveryEvent.codeChanged(String code) = CodeChanged;

  /// Check the code. Sent by the bloc itself on the sixth digit, and by
  /// "Try again" after an offline check.
  const factory PasswordRecoveryEvent.codeSubmitted() = CodeSubmitted;

  /// "Resend code" on A.7.
  const factory PasswordRecoveryEvent.resendRequested() = ResendRequested;

  /// The new password on A.8 changed to [password].
  const factory PasswordRecoveryEvent.newPasswordChanged(String password) =
      NewPasswordChanged;

  /// The confirmation on A.8 changed to [confirmation].
  const factory PasswordRecoveryEvent.confirmationChanged(
    String confirmation,
  ) = ConfirmationChanged;

  /// "Save and sign in" on A.8.
  const factory PasswordRecoveryEvent.newPasswordSubmitted() =
      NewPasswordSubmitted;

  /// The student went back one step, from A.7 or A.8 (FR-010, FR-016).
  const factory PasswordRecoveryEvent.backRequested() = BackRequested;

  /// "Continue" on A.9.
  const factory PasswordRecoveryEvent.continueRequested() = ContinueRequested;

  /// The student left the flow: everything typed is dropped (FR-029).
  const factory PasswordRecoveryEvent.flowExited() = FlowExited;

  /// A second of the resend countdown passed. Internal: the bloc adds it
  /// from its ticker; pages never send it.
  const factory PasswordRecoveryEvent.ticked() = Ticked;

  // Lets the variants extend this class, so they inherit toString.
  const PasswordRecoveryEvent._();

  // Emails, codes and passwords are personal data or secrets (FR-032).
  @override
  String toString() => switch (this) {
    EmailChanged() => 'PasswordRecoveryEvent.emailChanged(…)',
    FieldLeft(:final field) => 'PasswordRecoveryEvent.fieldLeft($field)',
    EmailSubmitted() => 'PasswordRecoveryEvent.emailSubmitted()',
    CodeChanged() => 'PasswordRecoveryEvent.codeChanged(…)',
    CodeSubmitted() => 'PasswordRecoveryEvent.codeSubmitted()',
    ResendRequested() => 'PasswordRecoveryEvent.resendRequested()',
    NewPasswordChanged() => 'PasswordRecoveryEvent.newPasswordChanged(…)',
    ConfirmationChanged() => 'PasswordRecoveryEvent.confirmationChanged(…)',
    NewPasswordSubmitted() => 'PasswordRecoveryEvent.newPasswordSubmitted()',
    BackRequested() => 'PasswordRecoveryEvent.backRequested()',
    ContinueRequested() => 'PasswordRecoveryEvent.continueRequested()',
    FlowExited() => 'PasswordRecoveryEvent.flowExited()',
    Ticked() => 'PasswordRecoveryEvent.ticked()',
  };
}
