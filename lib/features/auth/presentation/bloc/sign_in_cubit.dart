import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';

export 'sign_in_state.dart';

/// The Sign in form: inputs, submit and the 30-second wait (data-model §8).
///
/// It sends nothing while a request runs, while waiting, or while offline,
/// so taps and keyboard "done" can't send a second request (SC-006). On
/// success it holds the session; the page reports it to `AuthBloc`.
class SignInCubit extends Cubit<SignInState> {
  /// Creates the cubit. [now] is the clock the wait is measured with.
  SignInCubit({
    required SignInUseCase signIn,
    required GetSignInAttemptsUseCase getAttempts,
    required GetConnectivityStatusUseCase getConnectivity,
    required DateTime Function() now,
  }) : _signIn = signIn,
       _getAttempts = getAttempts,
       _getConnectivity = getConnectivity,
       _now = now,
       super(const SignInState());

  final SignInUseCase _signIn;
  final GetSignInAttemptsUseCase _getAttempts;
  final GetConnectivityStatusUseCase _getConnectivity;
  final DateTime Function() _now;

  // Set before the first await of a submit, so calls made in the same frame
  // see it; the state's status only changes after the connectivity check.
  bool _submitting = false;
  Timer? _ticker;
  DateTime? _waitUntil;

  /// Shows [banner] and fills in [prefillEmail], then picks up a wait that
  /// is still running, even one started before the app was closed
  /// (SC-012).
  Future<void> init({SignInBanner? banner, String? prefillEmail}) async {
    // Only when there is something to show: a first emit of an equal state
    // still notifies listeners.
    if (banner != null || prefillEmail != null) {
      emit(
        state.copyWith(
          banner: banner,
          email: prefillEmail == null
              ? state.email
              : EmailInput.dirty(prefillEmail),
        ),
      );
    }
    await _readWait();
  }

  /// Records a new email; an earlier error no longer applies.
  void emailChanged(String value) => emit(
    state.copyWith(email: EmailInput.dirty(value), error: _keptError()),
  );

  /// Records a new password; an earlier error no longer applies.
  void passwordChanged(String value) => emit(
    state.copyWith(
      password: RequiredPasswordInput.dirty(value),
      error: _keptError(),
    ),
  );

  /// The student left [field]: its message may show from now on (FR-008).
  void fieldLeft(SignInField field) {
    if (state.touched.contains(field)) return;
    emit(state.copyWith(touched: {...state.touched, field}));
  }

  /// Signs in with the typed email and password.
  Future<void> submit() async {
    if (_submitting || state.status.isInProgressOrSuccess || state.isWaiting) {
      return;
    }
    emit(state.copyWith(touched: SignInField.values.toSet()));
    if (!Formz.validate([state.email, state.password])) return;

    _submitting = true;
    try {
      final connectivity = await _getConnectivity(const NoParams());
      if (isClosed) return;
      // An unreadable status is not "offline": the request decides.
      if (connectivity case Right(value: ConnectivityStatus.offline)) {
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            error: SignInError.offline,
          ),
        );
        return;
      }

      emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
      final result = await _signIn(
        SignInParams(
          email: state.email.normalized,
          password: state.password.value,
        ),
      );
      if (isClosed) return;
      await _onResult(result);
    } finally {
      _submitting = false;
    }
  }

  Future<void> _onResult(Either<Failure, SignInOutcome> result) async {
    switch (result) {
      case Right(value: SignedIn(:final session)):
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.success,
            error: null,
            session: session,
          ),
        );
      case Right(value: InvalidCredentials()):
        // FR-013: the password is cleared; the email stays to fix a typo.
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            error: SignInError.invalidCredentials,
            password: const RequiredPasswordInput.pure(),
            touched: {...state.touched}..remove(SignInField.password),
          ),
        );
        // This failure may be the fifth, which starts the wait.
        await _readWait();
      case Right(value: TooManyAttempts()):
        emit(_failed(SignInError.tooManyAttempts));
      case Left(value: final failure):
        emit(_failed(_errorOf(failure)));
    }
  }

  SignInState _failed(SignInError error) =>
      state.copyWith(status: FormzSubmissionStatus.failure, error: error);

  static SignInError _errorOf(Failure failure) => switch (failure) {
    NetworkFailure() => SignInError.offline,
    TimeoutFailure() => SignInError.timeout,
    ServerFailure() ||
    ValidationFailure() ||
    UnauthorizedFailure() => SignInError.server,
    CacheFailure() || UnknownFailure() => SignInError.unknown,
  };

  // Editing clears a past error, except while waiting: the countdown is
  // what explains the disabled button.
  SignInError? _keptError() => state.isWaiting ? state.error : null;

  Future<void> _readWait() async {
    final attempts = await _getAttempts(const NoParams());
    if (isClosed) return;
    final waitUntil = attempts.toNullable()?.waitUntil;
    if (waitUntil == null || !_now().isBefore(waitUntil)) return;
    _waitUntil = waitUntil;
    _tick();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  // The time left is read from the clock on every tick rather than counted
  // down, so a late or skipped tick can't stretch the wait.
  void _tick() {
    final waitUntil = _waitUntil;
    if (waitUntil == null || isClosed) return;
    final remaining = waitUntil.difference(_now());
    if (remaining > Duration.zero) {
      emit(state.copyWith(waitRemaining: remaining));
      return;
    }
    _ticker?.cancel();
    _ticker = null;
    _waitUntil = null;
    emit(
      state.copyWith(
        waitRemaining: null,
        status: FormzSubmissionStatus.initial,
        error: null,
      ),
    );
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
