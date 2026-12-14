import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_change_password_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';

export 'delete_account_state.dart';

/// Confirm it's you (spec 009, US4): picks the proof the account can give,
/// collects it, sends the deletion and keeps the 5 wrong passwords / 30 s
/// wait, which it shares with Change password and not with Sign in.
///
/// Nothing is checked before the request: the server is the only one that
/// can tell a right password from a wrong one. So AD.5b, which comes after
/// the password is typed, can still end on AD.4 once the request is sent.
///
/// It sends nothing while a request runs, while waiting, or while offline,
/// so a second tap can't send a second request (FR-028). A 401 is left to
/// spec 003's expiry flow.
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  /// Creates the cubit. [ticker] drives the wait's countdown, and [now] is
  /// the clock it is measured with.
  DeleteAccountCubit({
    required DeleteAccountUseCase deleteAccount,
    required GetSignInMethodsUseCase getMethods,
    required GetChangePasswordAttemptsUseCase getAttempts,
    required GetConnectivityStatusUseCase getConnectivity,
    required Ticker ticker,
    required DateTime Function() now,
  }) : _deleteAccount = deleteAccount,
       _getMethods = getMethods,
       _getAttempts = getAttempts,
       _getConnectivity = getConnectivity,
       _ticker = ticker,
       _now = now,
       super(const DeleteAccountState());

  final DeleteAccountUseCase _deleteAccount;
  final GetSignInMethodsUseCase _getMethods;
  final GetChangePasswordAttemptsUseCase _getAttempts;
  final GetConnectivityStatusUseCase _getConnectivity;
  final Ticker _ticker;
  final DateTime Function() _now;

  // Set before the first await of a send, so two taps in the same frame
  // can't both pass.
  bool _submitting = false;
  StreamSubscription<void>? _countdown;
  DateTime? _waitUntil;

  /// Reads how the account can prove itself, and any wait still running.
  Future<void> load() async {
    final methods = (await _getMethods(const NoParams())).toNullable();
    if (isClosed || methods == null) return;
    final (mode, provider) = _modeOf(methods);
    emit(state.copyWith(mode: mode, provider: provider));
    if (mode != DeleteAccountMode.provider) await _readWait();
  }

  (DeleteAccountMode, SocialProvider?) _modeOf(SignInMethods methods) {
    final available = _deleteAccount.available;
    final appleOffered = available.contains(SocialProvider.apple);
    if (methods.password) {
      // AD.5b only where Apple can be asked: the phone knows the link, and
      // this phone offers Apple. Otherwise the password alone deletes, and
      // the backend withdraws Apple's side.
      return methods.apple && appleOffered
          ? (DeleteAccountMode.passwordAndApple, SocialProvider.apple)
          : (DeleteAccountMode.password, null);
    }
    // A provider-only account: Apple first when known, since only its sign-in
    // gives the code that withdraws the authorization. A phone that knows
    // neither (nothing recorded) asks for Google, which every phone offers.
    final provider = methods.apple && appleOffered
        ? SocialProvider.apple
        : methods.google
        ? SocialProvider.google
        : available.contains(SocialProvider.google)
        ? SocialProvider.google
        : available.firstOrNull ?? SocialProvider.google;
    return (DeleteAccountMode.provider, provider);
  }

  /// Records the typed password.
  void passwordChanged(String value) => emit(
    state.copyWith(
      password: RequiredPasswordInput.dirty(value),
      // Editing clears a past error, except while waiting: the countdown is
      // what explains the disabled button.
      error: state.isWaiting ? state.error : null,
    ),
  );

  /// The student left the password field: its message may show now.
  void passwordLeft() {
    if (!state.passwordTouched) emit(state.copyWith(passwordTouched: true));
  }

  /// "Delete my account" on AD.3. With a password only it sends the request;
  /// with Apple linked it goes on to AD.5b first.
  Future<void> submitPassword() async {
    if (_blocked || state.mode == DeleteAccountMode.provider) return;
    emit(state.copyWith(passwordTouched: true));
    if (!state.password.isValid) return;
    if (state.mode == DeleteAccountMode.passwordAndApple && !state.appleStep) {
      await _guarded(() async {
        if (!await _onlineOrFail()) return;
        emit(state.copyWith(appleStep: true, error: null));
      });
      return;
    }
    await _run(DeleteAccountParams.password(state.password.value));
  }

  /// "Continue with Apple / Google" on AD.5 and AD.5b.
  Future<void> continueWithProvider() async {
    if (_blocked) return;
    final provider = state.provider;
    switch (state.mode) {
      case DeleteAccountMode.provider when provider != null:
        await _run(DeleteAccountParams.provider(provider));
      case DeleteAccountMode.passwordAndApple when state.appleStep:
        await _run(
          DeleteAccountParams.passwordAndApple(state.password.value),
        );
      case _:
        return;
    }
  }

  bool get _blocked =>
      _submitting || state.status.isInProgressOrSuccess || state.isWaiting;

  Future<void> _guarded(Future<void> Function() body) async {
    _submitting = true;
    try {
      await body();
    } finally {
      _submitting = false;
    }
  }

  // An unreadable status is not "offline": the request decides.
  Future<bool> _onlineOrFail() async {
    final connectivity = await _getConnectivity(const NoParams());
    if (isClosed) return false;
    if (connectivity case Right(value: ConnectivityStatus.offline)) {
      emit(_failed(DeleteAccountError.offline));
      return false;
    }
    return true;
  }

  Future<void> _run(DeleteAccountParams params) => _guarded(() async {
    if (!await _onlineOrFail()) return;
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress, error: null));
    final result = await _deleteAccount(params);
    if (isClosed) return;
    await _onResult(result);
  });

  Future<void> _onResult(
    Either<Failure, DeleteAccountResult> result,
  ) async {
    switch (result) {
      case Right(value: DeleteAccountDone()):
        emit(state.copyWith(status: FormzSubmissionStatus.success));
      case Right(value: DeleteAccountWrongPassword()):
        // The field is cleared, and AD.5b goes back to the password (AD.4).
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            error: DeleteAccountError.wrongPassword,
            password: const RequiredPasswordInput.pure(),
            passwordTouched: false,
            appleStep: false,
          ),
        );
        // This failure may be the fifth, which starts the wait.
        await _readWait();
      case Right(value: DeleteAccountWrongAccount()):
        emit(_failed(DeleteAccountError.wrongAccount));
      case Right(value: DeleteAccountCancelled()):
        // A closed sheet does nothing and stays where it was.
        emit(
          state.copyWith(status: FormzSubmissionStatus.initial, error: null),
        );
      case Right(value: DeleteAccountProviderFailed(:final reason)):
        emit(
          _failed(switch (reason) {
            // Another provider holds the email: not this account's sign-in.
            SocialSignInFailure.otherAccountExists =>
              DeleteAccountError.wrongAccount,
            _ => DeleteAccountError.failed,
          }),
        );
      case Left(value: UnauthorizedFailure()):
        // Spec 003's expiry flow is already leaving this screen.
        emit(state.copyWith(status: FormzSubmissionStatus.failure));
      case Left():
        emit(_failed(DeleteAccountError.failed));
    }
  }

  DeleteAccountState _failed(DeleteAccountError error) =>
      state.copyWith(status: FormzSubmissionStatus.failure, error: error);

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
