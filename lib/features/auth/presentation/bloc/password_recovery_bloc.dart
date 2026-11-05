import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/request_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/confirmed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/otp_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_event.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';

export 'password_recovery_event.dart';
export 'password_recovery_state.dart';

part 'password_recovery_code_step.dart';
part 'password_recovery_reset_step.dart';

/// The reset flow, from the email to the new password (data-model §7).
///
/// One instance serves every step of a run of the flow: the flow's shell
/// route creates it and its pages share it (contracts/recovery-routing.md
/// §2). The email, code and passwords live only here, in memory, and
/// [FlowExited] drops them (FR-029).
///
/// Each request is guarded by a flag set before its first `await`, so ten
/// taps in one frame send one request (SC-003).
class PasswordRecoveryBloc
    extends Bloc<PasswordRecoveryEvent, PasswordRecoveryState> {
  /// Creates the bloc for [mode], with [email] filled in: the one typed on
  /// Sign in, or the signed-in student's. [now] is the clock the resend
  /// countdown is read from, and [ticker] paces it.
  PasswordRecoveryBloc({
    required RecoveryMode mode,
    required RequestResetCodeUseCase requestCode,
    required VerifyResetCodeUseCase verifyCode,
    required ResetPasswordUseCase resetPassword,
    required GetConnectivityStatusUseCase getConnectivity,
    required Ticker ticker,
    required DateTime Function() now,
    String? email,
  }) : _requestCode = requestCode,
       _verifyCode = verifyCode,
       _resetPassword = resetPassword,
       _getConnectivity = getConnectivity,
       _ticker = ticker,
       _now = now,
       super(
         PasswordRecoveryState(
           mode: mode,
           email: email == null || email.isEmpty
               ? const EmailInput.pure()
               : EmailInput.dirty(email),
           emailFixed:
               mode == RecoveryMode.ownAccount &&
               email != null &&
               email.isNotEmpty,
         ),
       ) {
    on<EmailChanged>(_onEmailChanged);
    on<FieldLeft>(_onFieldLeft);
    on<EmailSubmitted>(_onEmailSubmitted);
    on<CodeChanged>(_onCodeChanged);
    on<CodeSubmitted>(_onCodeSubmitted);
    on<ResendRequested>(_onResendRequested);
    on<NewPasswordChanged>(_onNewPasswordChanged);
    on<ConfirmationChanged>(_onConfirmationChanged);
    on<NewPasswordSubmitted>(_onNewPasswordSubmitted);
    on<ContinueRequested>(_onContinueRequested);
    on<BackRequested>(_onBackRequested);
    on<FlowExited>(_onFlowExited);
    on<Ticked>(_onTicked);
  }

  /// How long after a code is sent a new one may be requested: the
  /// server's limit (FR-009, research R1).
  static const Duration resendWait = Duration(seconds: 60);

  final RequestResetCodeUseCase _requestCode;
  final VerifyResetCodeUseCase _verifyCode;
  final ResetPasswordUseCase _resetPassword;
  final GetConnectivityStatusUseCase _getConnectivity;
  final Ticker _ticker;
  final DateTime Function() _now;

  // Set before the first await of a request, so events handled in the same
  // frame see it; the state's status only changes after the connectivity
  // check.
  bool _requesting = false;
  StreamSubscription<void>? _countdown;

  void _onEmailChanged(
    EmailChanged event,
    Emitter<PasswordRecoveryState> emit,
  ) {
    // The signed-in student's own email can't be changed (FR-027). An edit
    // while a request runs is kept: the request already holds the email it
    // sent, and the field must not disagree with the state.
    if (state.emailFixed) return;
    emit(
      state.copyWith(email: EmailInput.dirty(event.email), error: null),
    );
  }

  void _onFieldLeft(FieldLeft event, Emitter<PasswordRecoveryState> emit) {
    if (state.touched.contains(event.field)) return;
    emit(state.copyWith(touched: {...state.touched, event.field}));
  }

  Future<void> _onEmailSubmitted(
    EmailSubmitted event,
    Emitter<PasswordRecoveryState> emit,
  ) async {
    if (_requesting || state.isBusy) return;
    emit(state.copyWith(touched: {...state.touched, RecoveryField.email}));
    if (!state.email.isValid) return;

    final email = state.email.normalized;
    final resendAt = state.resendAt;
    // The code sent to this email a moment ago is still the live one:
    // asking again would only meet the server's limit (FR-010).
    if (email == state.requestedEmail &&
        resendAt != null &&
        _now().isBefore(resendAt)) {
      emit(state.copyWith(step: RecoveryStep.code, error: null));
      return;
    }

    _requesting = true;
    try {
      if (await _isOffline()) {
        emit(_failed(RecoveryError.offline));
        return;
      }
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.inProgress,
          error: null,
          notice: null,
        ),
      );
      final result = await _requestCode(RequestCodeParams(email: email));
      if (isClosed) return;
      switch (result) {
        case Right(value: CodeSent() || CodeSentUnconfirmed()):
          _codeSent(emit, email, resendWait);
        case Right(value: ResendTooSoon(:final seconds)):
          // The last code is still valid: on to the code step, with the
          // server's own wait and no message (FR-034).
          _codeSent(emit, email, Duration(seconds: seconds));
        case Left(value: final failure):
          emit(_failed(_errorOf(failure)));
      }
    } finally {
      _requesting = false;
    }
  }

  void _codeSent(
    Emitter<PasswordRecoveryState> emit,
    String email,
    Duration wait,
  ) {
    final resendAt = _now().add(wait);
    emit(
      state.copyWith(
        step: RecoveryStep.code,
        status: FormzSubmissionStatus.initial,
        error: null,
        requestedEmail: email,
        code: const OtpInput.pure(),
        resendAt: resendAt,
        resendRemaining: _remainingUntil(resendAt),
      ),
    );
    _startCountdown();
  }

  void _onFlowExited(FlowExited event, Emitter<PasswordRecoveryState> emit) {
    _stopCountdown();
    // Only the mode survives: everything typed or received is dropped.
    emit(PasswordRecoveryState(mode: state.mode));
  }

  // What's left is read from the clock on every tick rather than counted
  // down, so time spent in the background counts (spec edge case).
  void _onTicked(Ticked event, Emitter<PasswordRecoveryState> emit) {
    final resendAt = state.resendAt;
    final remaining = resendAt == null ? null : _remainingUntil(resendAt);
    if (remaining == null) _stopCountdown();
    emit(state.copyWith(resendRemaining: remaining));
  }

  Duration? _remainingUntil(DateTime resendAt) {
    final remaining = resendAt.difference(_now());
    return remaining > Duration.zero ? remaining : null;
  }

  void _startCountdown() {
    _stopCountdown();
    _countdown = _ticker
        .every(const Duration(seconds: 1))
        .listen((_) => add(const PasswordRecoveryEvent.ticked()));
  }

  void _stopCountdown() {
    unawaited(_countdown?.cancel());
    _countdown = null;
  }

  // An unreadable status is not "offline": the request decides.
  Future<bool> _isOffline() async {
    final connectivity = await _getConnectivity(const NoParams());
    if (connectivity case Right(value: ConnectivityStatus.offline)) {
      return true;
    }
    return false;
  }

  PasswordRecoveryState _failed(RecoveryError error) =>
      state.copyWith(status: FormzSubmissionStatus.failure, error: error);

  static RecoveryError _errorOf(Failure failure) => switch (failure) {
    NetworkFailure() => RecoveryError.offline,
    TimeoutFailure() => RecoveryError.timeout,
    ServerFailure(statusCode: 429) => RecoveryError.tooManyAttempts,
    ServerFailure() ||
    ValidationFailure() ||
    UnauthorizedFailure() => RecoveryError.server,
    CacheFailure() || UnknownFailure() => RecoveryError.unknown,
  };

  // The state goes with the bloc; only the ticker outlives it unless
  // cancelled.
  @override
  Future<void> close() {
    _stopCountdown();
    return super.close();
  }
}
