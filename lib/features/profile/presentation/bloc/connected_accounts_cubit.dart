import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/domain/entities/connect_provider.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_change_password_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_connect_provider_usecase.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connect_password_input.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'connected_accounts_state.dart';

/// Connected accounts (spec 009, US9): the rows, and Connect for a password
/// account (the provider's sheet, then the password once in ST.5).
///
/// - The rows come from the phone's record (`GetSignInMethodsUseCase`), so a
///   method the phone hasn't seen shows Connect, and none is claimed that
///   wasn't seen (FR-038). A provider's email shows only for a connection
///   made while this screen is open.
/// - A provider-only account is offered no Connect (FR-042).
/// - A wrong password keeps the sheet open, and 5 in a row wait 30 s on
///   Change password's count (FR-041).
/// - It sends nothing while a Connect runs, while waiting, or offline. A 401
///   is left to spec 003's expiry flow.
///
/// The provider's token stays in this cubit's memory, never in the state,
/// and the phone signs out of the provider whenever the Connect ends.
class ConnectedAccountsCubit extends Cubit<ConnectedAccountsState> {
  /// Creates the cubit; call [load] to read the rows. [ticker] drives the
  /// wait's countdown and [now] is the clock it is measured with.
  ConnectedAccountsCubit({
    required GetSignInMethodsUseCase getMethods,
    required StartConnectProviderUseCase startConnect,
    required ConnectProviderUseCase connectProvider,
    required DiscardSocialSignInUseCase discard,
    required GetChangePasswordAttemptsUseCase getAttempts,
    required GetConnectivityStatusUseCase getConnectivity,
    required Ticker ticker,
    required DateTime Function() now,
  }) : _getMethods = getMethods,
       _startConnect = startConnect,
       _connect = connectProvider,
       _discard = discard,
       _getAttempts = getAttempts,
       _getConnectivity = getConnectivity,
       _ticker = ticker,
       _now = now,
       super(const ConnectedAccountsState());

  final GetSignInMethodsUseCase _getMethods;
  final StartConnectProviderUseCase _startConnect;
  final ConnectProviderUseCase _connect;
  final DiscardSocialSignInUseCase _discard;
  final GetChangePasswordAttemptsUseCase _getAttempts;
  final GetConnectivityStatusUseCase _getConnectivity;
  final Ticker _ticker;
  final DateTime Function() _now;

  // The provider's fresh token, between its sheet and the password's.
  ConnectGrant? _grant;
  // Set before the first await of a step, so two taps in the same frame
  // can't both pass.
  bool _working = false;
  StreamSubscription<void>? _countdown;
  DateTime? _waitUntil;

  /// Reads the rows from the phone.
  Future<void> load() async {
    final methods = (await _getMethods(const NoParams())).toNullable();
    if (isClosed) return;
    emit(
      state.copyWith(methods: methods, offered: _startConnect.available),
    );
  }

  /// Connect on a provider's row: opens the provider's sheet, then the
  /// password sheet (ST.5). Does nothing for a provider-only account.
  Future<void> connect(SocialProvider provider) async {
    if (_working || state.isBusy || !state.canConnect) return;
    _working = true;
    try {
      if (!await _online()) {
        emit(
          state.copyWith(
            notice: ConnectedAccountsNotice.offline,
            provider: provider,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          step: ConnectStep.signingIn,
          provider: provider,
          notice: null,
          justConnected: null,
        ),
      );
      final result = await _startConnect(provider);
      if (isClosed) return;
      switch (result) {
        case ConnectStartReady(:final grant):
          _grant = grant;
          emit(
            state.copyWith(
              step: ConnectStep.password,
              password: const ConnectPasswordInput.pure(),
              passwordTouched: false,
              sheetError: null,
              waitRemaining: null,
            ),
          );
          await _readWait();
        case ConnectStartCancelled():
          // A closed provider sheet does nothing (FR-004).
          emit(state.copyWith(step: ConnectStep.idle));
        case ConnectStartFailed():
          emit(
            state.copyWith(
              step: ConnectStep.idle,
              notice: ConnectedAccountsNotice.failed,
            ),
          );
      }
    } finally {
      _working = false;
    }
  }

  /// Records the typed password.
  void passwordChanged(String value) {
    if (!state.sheetOpen) return;
    emit(
      state.copyWith(
        password: ConnectPasswordInput.dirty(value),
        sheetError: null,
      ),
    );
  }

  /// The student left the password field: its message may show now.
  void passwordLeft() {
    if (state.sheetOpen && !state.passwordTouched) {
      emit(state.copyWith(passwordTouched: true));
    }
  }

  /// "Connect" in the sheet: links the provider with the typed password.
  Future<void> submit() async {
    final grant = _grant;
    if (grant == null ||
        _working ||
        state.step != ConnectStep.password ||
        state.isWaiting) {
      return;
    }
    emit(state.copyWith(passwordTouched: true));
    if (!state.password.isValid) return;
    _working = true;
    try {
      if (!await _online()) {
        emit(state.copyWith(sheetError: ConnectSheetError.offline));
        return;
      }
      emit(state.copyWith(step: ConnectStep.connecting, sheetError: null));
      final result = await _connect(
        ConnectProviderParams(grant: grant, password: state.password.value),
      );
      if (isClosed) return;
      await _onResult(result, grant);
    } finally {
      _working = false;
    }
  }

  /// "Cancel", a dismissed sheet or the system back on the password sheet:
  /// nothing is linked and the phone signs out of the provider.
  Future<void> cancel() async {
    if (state.step != ConnectStep.password || _working) return;
    await _end();
    if (isClosed) return;
    emit(_idle());
  }

  /// The toast of ST.6 was shown.
  void toastShown() {
    if (state.justConnected != null) emit(state.copyWith(justConnected: null));
  }

  Future<void> _onResult(
    Either<Failure, LinkOutcome> result,
    ConnectGrant grant,
  ) async {
    switch (result) {
      case Right(value: LinkSignedIn() || LinkAlreadyLinked()):
        // Already connected to this same account turns the row Connected
        // without an error (FR-043).
        _grant = null;
        final methods = (await _getMethods(const NoParams())).toNullable();
        if (isClosed) return;
        final email = grant.providerEmail;
        emit(
          _idle().copyWith(
            methods: methods ?? state.methods,
            emails: {
              ...state.emails,
              if (email != null && email.isNotEmpty) grant.provider: email,
            },
            justConnected: grant.provider,
          ),
        );
      case Right(value: LinkWrongPassword()):
        // The field is cleared, and the sheet stays open (ST.5).
        emit(
          state.copyWith(
            step: ConnectStep.password,
            sheetError: ConnectSheetError.wrongPassword,
            password: const ConnectPasswordInput.pure(),
            passwordTouched: false,
          ),
        );
        // This failure may be the fifth, which starts the wait.
        await _readWait();
      case Right(value: LinkLinkedElsewhere()):
        _grant = null;
        emit(_idle(notice: ConnectedAccountsNotice.linkedElsewhere));
      case Right(value: LinkRefused()):
        // The token was refused (it expired); the student asks again.
        _grant = null;
        emit(_idle(notice: ConnectedAccountsNotice.failed));
      case Left(value: UnauthorizedFailure()):
        // Spec 003's expiry flow is already leaving this screen.
        await _end();
        if (isClosed) return;
        emit(_idle());
      case Left():
        // Nothing changed; the sheet stays to try again.
        emit(
          state.copyWith(
            step: ConnectStep.password,
            sheetError: ConnectSheetError.failed,
          ),
        );
    }
  }

  // Drops the token and signs the phone out of the provider.
  Future<void> _end() async {
    _grant = null;
    await _countdown?.cancel();
    _countdown = null;
    _waitUntil = null;
    await _discard();
  }

  ConnectedAccountsState _idle({ConnectedAccountsNotice? notice}) =>
      state.copyWith(
        step: ConnectStep.idle,
        notice: notice,
        password: const ConnectPasswordInput.pure(),
        passwordTouched: false,
        sheetError: null,
        waitRemaining: null,
      );

  // An unreadable status is not "offline": the request decides.
  Future<bool> _online() async {
    final connectivity = await _getConnectivity(const NoParams());
    return connectivity.toNullable() != ConnectivityStatus.offline;
  }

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
    emit(state.copyWith(waitRemaining: null, sheetError: null));
  }

  @override
  Future<void> close() async {
    await _countdown?.cancel();
    // A sheet that is gone with the provider still signed in.
    if (_grant != null) {
      _grant = null;
      unawaited(_discard());
    }
    return super.close();
  }
}
