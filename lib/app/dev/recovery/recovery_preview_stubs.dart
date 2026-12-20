import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The student of the Recovery screens: the fixtures' masked email.
const Student previewStudent = Student(
  firstName: 'Sample',
  lastName: 'Student',
  email: 'student@example.com',
);

/// What a code check answers in the Recovery screens, for A.7's states.
enum PreviewCodeReply {
  /// The code is right: on to A.8.
  accepted,

  /// "That code isn't right."
  invalid,

  /// The code is too old.
  expired,

  /// Too many wrong codes.
  tooMany,

  /// Answers after [PreviewAuthRepository.checkingTime], refusing the
  /// code: A.7 shows "Checking the code…" that long, then can be left
  /// (back is ignored while a check runs).
  checking,
}

/// An in-memory [AuthRepository] with fixed outcomes, for the dev-only
/// Recovery screens (spec 004, T049). It sends nothing and saves nothing.
///
/// A sign-in is always refused, so Sign in never hands a session to
/// `AuthBloc`; a reset signs in with a session that exists only here.
class PreviewAuthRepository implements AuthRepository {
  /// Creates the repository, answering code checks with [codeReply].
  PreviewAuthRepository({this.codeReply = PreviewCodeReply.accepted});

  /// What a code check answers.
  final PreviewCodeReply codeReply;

  /// How long a [PreviewCodeReply.checking] check takes.
  static const Duration checkingTime = Duration(seconds: 10);

  /// Every call, by method name, oldest first.
  final List<String> calls = [];

  @override
  Future<Either<Failure, SignInOutcome>> signIn(SignInParams params) async {
    calls.add('signIn');
    return const Right(InvalidCredentials());
  }

  @override
  Future<Either<Failure, DeleteAccountOutcome>> deleteAccount(
    DeleteAccountProof proof,
  ) async {
    calls.add('deleteAccount');
    return const Left(Failure.unknown());
  }

  @override
  Future<Either<Failure, CreateAccountOutcome>> createAccount(
    CreateAccountParams params,
  ) async {
    calls.add('createAccount');
    return const Left(Failure.unknown());
  }

  @override
  Future<void> signOut() async => calls.add('signOut');

  @override
  Future<LaunchState> restoreSession() async {
    calls.add('restoreSession');
    return const SignedOutAtLaunch(onboardingSeen: true);
  }

  @override
  Future<void> expireSession() async => calls.add('expireSession');

  @override
  Stream<void> get sessionExpired => const Stream<void>.empty();

  @override
  Future<bool> isReturningStudent(Session session) async {
    calls.add('isReturningStudent');
    return true;
  }

  @override
  Future<Student?> currentStudent() async {
    calls.add('currentStudent');
    return null;
  }

  @override
  Future<Either<Failure, RequestCodeOutcome>> requestResetCode(
    RequestCodeParams params,
  ) async {
    calls.add('requestResetCode');
    return const Right(CodeSent());
  }

  @override
  Future<Either<Failure, VerifyCodeOutcome>> verifyResetCode(
    VerifyCodeParams params,
  ) {
    calls.add('verifyResetCode');
    return switch (codeReply) {
      PreviewCodeReply.accepted => Future.value(const Right(CodeAccepted())),
      PreviewCodeReply.invalid => Future.value(const Right(CodeInvalid())),
      PreviewCodeReply.expired => Future.value(const Right(CodeExpired())),
      PreviewCodeReply.tooMany => Future.value(
        const Right(CodeAttemptsExceeded()),
      ),
      PreviewCodeReply.checking => Future.delayed(
        checkingTime,
        () => const Right(CodeInvalid()),
      ),
    };
  }

  @override
  Future<Either<Failure, ResetPasswordOutcome>> resetPassword(
    ResetPasswordParams params,
  ) async {
    calls.add('resetPassword');
    return const Right(
      PasswordResetAndSignedIn(
        Session(
          token: 'preview',
          userId: 'preview',
          expiresAt: null,
          student: previewStudent,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, ChangePasswordOutcome>> changePassword(
    ChangePasswordParams params,
  ) async {
    calls.add('changePassword');
    return const Right(PasswordChanged());
  }
}

/// An in-memory [AuthPreferencesRepository]: no wait, nothing kept.
class PreviewPreferencesRepository implements AuthPreferencesRepository {
  @override
  Future<void> continueAsGuest() async {}

  @override
  Future<void> leaveGuestMode() async {}

  @override
  Future<void> markOnboardingSeen() async {}

  @override
  Future<SignInAttempts> readAttempts() async => SignInAttempts.none;

  @override
  Future<SignInAttempts> recordFailure(DateTime now) async =>
      SignInAttempts.none;

  @override
  Future<void> clearAttempts() async {}

  @override
  Future<ChangePasswordAttempts> readChangeAttempts() async =>
      ChangePasswordAttempts.none;

  @override
  Future<ChangePasswordAttempts> recordChangeFailure(DateTime now) async =>
      ChangePasswordAttempts.none;

  @override
  Future<void> clearChangeAttempts() async {}
}

/// A [ConnectivityService] that is always online, so a request goes to the
/// stub instead of stopping at the offline message.
class PreviewConnectivityService implements ConnectivityService {
  @override
  Future<ConnectivityStatus> currentStatus() async => ConnectivityStatus.online;

  @override
  Stream<ConnectivityStatus> get onStatusChanged =>
      const Stream<ConnectivityStatus>.empty();
}

/// A [SocialAuthService] that offers no provider, so Sign in in the Recovery
/// screens shows no Google or Apple button and never reaches Firebase.
class PreviewSocialAuthService implements SocialAuthService {
  @override
  List<SocialProvider> get available => const [];

  @override
  Future<SocialSignInResult> signIn(SocialProvider provider) async =>
      const SocialCancelled();

  @override
  Future<bool> revokeApple(String authorizationCode) async => false;

  @override
  Future<bool> deleteSignedInUser() async => false;

  @override
  Future<void> signOut() async {}
}

/// A [SocialAuthRepository] that fails every call; the preview offers no
/// provider, so nothing calls it.
class PreviewSocialAuthRepository implements SocialAuthRepository {
  @override
  Future<Either<Failure, SocialLoginOutcome>> socialLogin(
    SocialProvider provider,
    String idToken,
  ) async => left(const Failure.unknown());

  @override
  Future<Either<Failure, CompleteAccountOutcome>> completeAccount({
    required SocialProvider provider,
    required String idToken,
    required String firstName,
    required String lastName,
    required String email,
    required String phoneE164,
  }) async => left(const Failure.unknown());

  @override
  Future<Either<Failure, LinkOutcome>> link({
    required SocialProvider provider,
    required String idToken,
    required String password,
    String? email,
  }) async => left(const Failure.unknown());

  @override
  Future<Either<Failure, LinkOutcome>> connect({
    required SocialProvider provider,
    required String idToken,
    required String password,
    String? providerEmail,
  }) async => left(const Failure.unknown());
}
