import 'package:apply_uni_app/app/dev/recovery/recovery_preview_stubs.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/request_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/watch_session_expiry_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';

/// The blocs of one Recovery screens entry (spec 004, T049), built from the
/// real use cases over the in-memory stubs, never from get_it.
///
/// The `AuthBloc` is the entry's own, so A.9's Continue and Sign in never
/// reach the app's session.
final class RecoveryPreviewKit {
  /// Creates the kit; code checks answer [codeReply], and the countdowns
  /// run on [ticker].
  RecoveryPreviewKit({
    required this.ticker,
    PreviewCodeReply codeReply = PreviewCodeReply.accepted,
  }) : auth = PreviewAuthRepository(codeReply: codeReply);

  /// The stub behind every use case.
  final PreviewAuthRepository auth;

  /// The countdowns' ticker.
  final Ticker ticker;

  final PreviewPreferencesRepository _preferences =
      PreviewPreferencesRepository();
  final PreviewConnectivityService _connectivity = PreviewConnectivityService();
  Duration _skipped = Duration.zero;

  /// The clock the blocs read: the real one, moved on by [skip].
  DateTime now() => DateTime.now().add(_skipped);

  /// Moves the clock on by [duration], so a countdown ends at its next
  /// tick.
  void skip(Duration duration) => _skipped += duration;

  /// The reset flow's bloc for [mode], with the student's email filled in.
  PasswordRecoveryBloc recoveryBloc(RecoveryMode mode) => PasswordRecoveryBloc(
    mode: mode,
    email: previewStudent.email,
    requestCode: RequestResetCodeUseCase(auth),
    verifyCode: VerifyResetCodeUseCase(auth),
    resetPassword: ResetPasswordUseCase(auth, _preferences),
    getConnectivity: GetConnectivityStatusUseCase(_connectivity),
    ticker: ticker,
    now: now,
  );

  /// A signed-out `AuthBloc` of the entry's own.
  AuthBloc authBloc() => AuthBloc(
    initial: const AuthState.unauthenticated(),
    watchSessionExpiry: WatchSessionExpiryUseCase(auth),
    expireSession: ExpireSessionUseCase(auth, _preferences),
    checkReturningStudent: CheckReturningStudentUseCase(auth),
    signOut: SignOutUseCase(auth, _preferences),
    continueAsGuest: ContinueAsGuestUseCase(_preferences),
  );

  /// Sign in's form; a sign-in is always refused.
  SignInCubit signInCubit() => SignInCubit(
    signIn: SignInUseCase(auth, _preferences, now: now),
    getAttempts: GetSignInAttemptsUseCase(_preferences),
    getConnectivity: GetConnectivityStatusUseCase(_connectivity),
    now: now,
  );

  /// Sign in's provider buttons: none are offered, so nothing is shown.
  SocialSignInCubit socialSignInCubit() => SocialSignInCubit(
    signIn: SocialSignInUseCase(
      PreviewSocialAuthService(),
      PreviewSocialAuthRepository(),
      _preferences,
      SocialSignInSession(),
    ),
    getConnectivity: GetConnectivityStatusUseCase(_connectivity),
  );

  /// Always online.
  ConnectivityCubit connectivityCubit() => ConnectivityCubit(
    watchConnectivity: WatchConnectivityUseCase(_connectivity),
  );
}
