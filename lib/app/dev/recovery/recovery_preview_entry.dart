import 'package:apply_uni_app/app/dev/recovery/recovery_preview_stubs.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';

/// The states the Recovery screens open (spec 004, T049). Labels are
/// English: the page is never user-facing (research R15 of spec 002).
enum RecoveryPreviewEntry {
  /// A.7 with the code just sent and the countdown running.
  codeIdle('A.7 Code', 'Code sent; the resend countdown running'),

  /// A.7 while the code is checked.
  codeChecking(
    'A.7 Checking',
    'The code being checked',
    codeReply: PreviewCodeReply.checking,
  ),

  /// A.7 after a wrong code.
  codeInvalid(
    'A.7 Wrong code',
    'The code refused',
    codeReply: PreviewCodeReply.invalid,
  ),

  /// A.7 after an expired code.
  codeExpired(
    'A.7 Expired code',
    'The code too old',
    codeReply: PreviewCodeReply.expired,
  ),

  /// A.7 after too many wrong codes.
  codeTooMany(
    'A.7 Too many attempts',
    'A new code needed',
    codeReply: PreviewCodeReply.tooMany,
  ),

  /// A.7 with "Resend code" available.
  codeResend('A.7 Resend available', 'The countdown over'),

  /// A.8.
  newPassword('A.8 New password', 'After the code was accepted'),

  /// A.9.
  done('A.9 Password updated', 'Continue comes back here'),

  /// A.6 for the signed-in student's own account.
  ownAccountEmail(
    'A.6 Own account',
    'From Change password: the email fixed',
    mode: RecoveryMode.ownAccount,
  ),

  /// Sign in with the "password updated" banner.
  signInBanner(
    'Sign in, password updated',
    'After a reset whose sign-in failed',
  );

  const RecoveryPreviewEntry(
    this.title,
    this.subtitle, {
    this.codeReply = PreviewCodeReply.accepted,
    this.mode = RecoveryMode.public,
  });

  /// The row's title.
  final String title;

  /// The row's subtitle.
  final String subtitle;

  /// What the stub answers to the code.
  final PreviewCodeReply codeReply;

  /// The flow's mode.
  final RecoveryMode mode;
}
