import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_change_password_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/change_password_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/changed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/confirmed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';

export 'change_password_state.dart';

/// The Change password form (A.15, data-model §8): three fields, the
/// submit, and the 30 s wait after five wrong current passwords in a row
/// (FR-024a).
///
/// It sends nothing while a request runs, while waiting, or while offline,
/// so taps and keyboard "done" can't send a second request. A wrong current
/// password is a field message and never ends the session (FR-021); a 401
/// is left to spec 003's expiry flow (FR-026).
class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  /// Creates the cubit. [ticker] drives the wait's countdown, and [now] is
  /// the clock it is measured with.
  ChangePasswordCubit({
    required ChangePasswordUseCase changePassword,
    required GetChangePasswordAttemptsUseCase getAttempts,
    required GetConnectivityStatusUseCase getConnectivity,
    required Ticker ticker,
    required DateTime Function() now,
  }) : _changePassword = changePassword,
       _getAttempts = getAttempts,
       _getConnectivity = getConnectivity,
       _ticker = ticker,
       _now = now,
       super(const ChangePasswordState());

  final ChangePasswordUseCase _changePassword;
  final GetChangePasswordAttemptsUseCase _getAttempts;
  final GetConnectivityStatusUseCase _getConnectivity;
  final Ticker _ticker;
  final DateTime Function() _now;

  // The server's name of the new-password field, in its validation replies.
  static const _newPasswordKey = 'newpassword';

  // Set before the first await of a submit, so calls made in the same frame
  // see it; the state's status only changes after the connectivity check.
  bool _submitting = false;
  StreamSubscription<void>? _countdown;
  DateTime? _waitUntil;

  /// Picks up a wait that is still running, even one started before the
  /// app was closed.
  Future<void> init() => _readWait();

  /// Records the current password; the new one is checked against it.
  void currentChanged(String value) => emit(
    state.copyWith(
      current: RequiredPasswordInput.dirty(value),
      newPassword: state.newPassword.against(value),
      error: _keptError(),
    ),
  );

  /// Records the new password; the confirmation is checked against it.
  void newPasswordChanged(String value) => emit(
    state.copyWith(
      newPassword: ChangedPasswordInput.dirty(
        current: state.current.value,
        value: value,
      ),
      confirmation: state.confirmation.against(value),
      error: _keptError(),
    ),
  );

  /// Records the confirmation.
  void confirmationChanged(String value) => emit(
    state.copyWith(
      confirmation: ConfirmedPasswordInput.dirty(
        password: state.newPassword.value,
        value: value,
      ),
      error: _keptError(),
    ),
  );

  /// The student left [field]: its message may show from now on.
  void fieldLeft(ChangePasswordField field) {
    if (state.touched.contains(field)) return;
    emit(state.copyWith(touched: {...state.touched, field}));
  }

  /// Changes the password to the typed new one.
  Future<void> submit() async {
    if (_submitting || state.status.isInProgressOrSuccess || state.isWaiting) {
      return;
    }
    emit(state.copyWith(touched: ChangePasswordField.values.toSet()));
    if (!Formz.validate([
      state.current,
      state.newPassword,
      state.confirmation,
    ])) {
      return;
    }

    _submitting = true;
    try {
      final connectivity = await _getConnectivity(const NoParams());
      if (isClosed) return;
      // An unreadable status is not "offline": the request decides.
      if (connectivity case Right(value: ConnectivityStatus.offline)) {
        emit(_failed(ChangePasswordError.offline));
        return;
      }

      emit(
        state.copyWith(status: FormzSubmissionStatus.inProgress, error: null),
      );
      final result = await _changePassword(
        ChangePasswordParams(
          currentPassword: state.current.value,
          newPassword: state.newPassword.value,
        ),
      );
      if (isClosed) return;
      await _onResult(result);
    } finally {
      _submitting = false;
    }
  }

  Future<void> _onResult(Either<Failure, ChangePasswordOutcome> result) async {
    switch (result) {
      case Right(value: PasswordChanged()):
        emit(
          state.copyWith(status: FormzSubmissionStatus.success, error: null),
        );
      case Right(value: WrongCurrentPassword()):
        // Only the current password is cleared, so the new one, already
        // typed twice, stays (FR-021).
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            error: ChangePasswordError.wrongCurrent,
            current: const RequiredPasswordInput.pure(),
            newPassword: state.newPassword.against(''),
            touched: {...state.touched}..remove(ChangePasswordField.current),
          ),
        );
        // This failure may be the fifth, which starts the wait.
        await _readWait();
      case Left(value: final ValidationFailure failure)
          when failure.hasFieldErrorsOnly(const {_newPasswordKey}):
        // FR-015: the server refused the password itself; the field gets a
        // message of ours, never the server's.
        emit(_failed(ChangePasswordError.passwordRejected));
      case Left(value: UnauthorizedFailure()):
        // Spec 003's expiry flow is already leaving this screen (FR-026);
        // nothing to show here.
        emit(state.copyWith(status: FormzSubmissionStatus.failure));
      case Left(value: final failure):
        emit(_failed(_errorOf(failure)));
    }
  }

  ChangePasswordState _failed(ChangePasswordError error) =>
      state.copyWith(status: FormzSubmissionStatus.failure, error: error);

  static ChangePasswordError _errorOf(Failure failure) => switch (failure) {
    NetworkFailure() => ChangePasswordError.offline,
    TimeoutFailure() => ChangePasswordError.timeout,
    // FR-034; not a wrong current password, so not counted.
    ServerFailure(statusCode: 429) => ChangePasswordError.tooManyAttempts,
    ServerFailure() ||
    ValidationFailure() ||
    UnauthorizedFailure() => ChangePasswordError.server,
    CacheFailure() || UnknownFailure() => ChangePasswordError.unknown,
  };

  // Editing clears a past error, except while waiting: the countdown is
  // what explains the disabled button.
  ChangePasswordError? _keptError() => state.isWaiting ? state.error : null;

  Future<void> _readWait() async {
    final attempts = await _getAttempts(const NoParams());
    if (isClosed) return;
    final waitUntil = attempts.toNullable()?.waitUntil;
    if (waitUntil == null || !_now().isBefore(waitUntil)) return;
    _waitUntil = waitUntil;
    _tick();
    unawaited(_countdown?.cancel());
    _countdown = _ticker
        .every(const Duration(seconds: 1))
        .listen((_) => _tick());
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
    unawaited(_countdown?.cancel());
    _countdown = null;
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
  Future<void> close() async {
    await _countdown?.cancel();
    return super.close();
  }
}
