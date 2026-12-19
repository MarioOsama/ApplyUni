import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:fpdart/fpdart.dart';

/// The student's session: signing in and out, creating an account,
/// recovering and changing the password, and what the device remembers
/// between launches (data-model §2; spec 004 data-model §2).
///
/// No method throws. The ones returning an `Either` report transport
/// problems as core `Failure`s; the others can't fail in a way the UI acts
/// on, so storage errors are logged as types only and treated as "no
/// session".
abstract interface class AuthRepository {
  /// Signs in with [params] and, on success, saves the session.
  Future<Either<Failure, SignInOutcome>> signIn(SignInParams params);

  /// Creates a student account with [params], then signs in to it and saves
  /// the session (research R3).
  Future<Either<Failure, CreateAccountOutcome>> createAccount(
    CreateAccountParams params,
  );

  /// Signs out: clears the session and every per-student value on the device
  /// first, then tells the server when it can. Always succeeds on the device
  /// (FR-024).
  Future<void> signOut();

  /// Reads the stored session at launch and decides where the app starts
  /// (FR-017).
  Future<LaunchState> restoreSession();

  /// Clears the session after the server rejected it, keeping the marker
  /// that tells whether the same student signs back in (research R7).
  Future<void> expireSession();

  /// Emits once each time the server rejects the current session.
  Stream<void> get sessionExpired;

  /// Whether [session] belongs to the student whose session expired last,
  /// or no session expired: only then may sign-in return to where that
  /// student was (research R7).
  Future<bool> isReturningStudent(Session session);

  /// The signed-in student, or `null` without a session.
  Future<Student?> currentStudent();

  /// Asks the server to email a reset code to [params]' email (spec 004).
  ///
  /// The reply is the same whether or not the email has an account
  /// (FR-003). No reply within 90 s is [CodeSentUnconfirmed], not a failure
  /// (research R4).
  Future<Either<Failure, RequestCodeOutcome>> requestResetCode(
    RequestCodeParams params,
  );

  /// Checks a reset code. Checking doesn't use the code up.
  Future<Either<Failure, VerifyCodeOutcome>> verifyResetCode(
    VerifyCodeParams params,
  );

  /// Resets the password with an accepted code, then signs in with the new
  /// password and saves the session (research R3).
  ///
  /// A sign-in that fails after the reset is
  /// [PasswordResetButSignInFailed], never a failure: the password did
  /// change. A password the server refuses is `Failure.validation` on
  /// `NewPassword`.
  Future<Either<Failure, ResetPasswordOutcome>> resetPassword(
    ResetPasswordParams params,
  );

  /// Changes the signed-in student's password. The session stays valid
  /// (research R5); a 401 is `Failure.unauthorized`.
  Future<Either<Failure, ChangePasswordOutcome>> changePassword(
    ChangePasswordParams params,
  );

  /// Deletes the signed-in student's account, proven by [proof] (spec 009,
  /// US4, research R10).
  ///
  /// On a 200 the device is cleaned up as a sign-out does, with no logout
  /// request, then Apple's authorization is withdrawn when the proof carries
  /// Apple's code. A refused password or provider token is an outcome; every
  /// other failure leaves the session and the data untouched. A 401 is
  /// `Failure.unauthorized`, and spec 003's expiry flow takes over.
  Future<Either<Failure, DeleteAccountOutcome>> deleteAccount(
    DeleteAccountProof proof,
  );
}
