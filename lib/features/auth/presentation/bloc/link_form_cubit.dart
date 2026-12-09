import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_pending_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/link_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';

export 'link_account_state.dart';

/// What Link account (A.19, A.20) and Link your existing account (A.23)
/// share: the password, the send, the wrong-password wait and the ways out
/// (spec 009, US3).
///
/// It sends nothing while a request or a provider sheet runs, while the
/// sign-in's 30-second wait runs, or while offline, so taps and the
/// keyboard's "done" can't send twice. The counter of wrong passwords is
/// Sign in's: the use case keeps it, and this reads the wait it starts.
///
/// The two screens differ only in the email: `LinkAccountCubit` shows the
/// account's, locked; the other asks for it.
abstract class LinkFormCubit extends Cubit<LinkAccountState> {
  /// Creates the cubit in [initial]. [now] is the clock the wait is measured
  /// with and [ticker] drives its countdown.
  LinkFormCubit({
    required LinkAccountState initial,
    required GetPendingSocialSignInUseCase getPending,
    required LinkSocialAccountUseCase link,
    required SocialSignInUseCase signIn,
    required DiscardSocialSignInUseCase discard,
    required GetSignInAttemptsUseCase getAttempts,
    required GetConnectivityStatusUseCase getConnectivity,
    required Ticker ticker,
    required DateTime Function() now,
  }) : _getPending = getPending,
       _link = link,
       _signIn = signIn,
       _discard = discard,
       _getAttempts = getAttempts,
       _getConnectivity = getConnectivity,
       _ticker = ticker,
       _now = now,
       super(initial);

  final GetPendingSocialSignInUseCase _getPending;
  final LinkSocialAccountUseCase _link;
  final SocialSignInUseCase _signIn;
  final DiscardSocialSignInUseCase _discard;
  final GetSignInAttemptsUseCase _getAttempts;
  final GetConnectivityStatusUseCase _getConnectivity;
  final Ticker _ticker;
  final DateTime Function() _now;

  // Set before the first await of a send or a provider call, so calls made
  // in the same frame see it; the state only changes after the connectivity
  // check.
  bool _running = false;
  StreamSubscription<void>? _countdown;
  DateTime? _waitUntil;

  /// Reads the pending sign-in into the form and picks up a wait that is
  /// still running, even one started on Sign in: the counter is shared.
  Future<void> init() async {
    final pending = _getPending();
    if (pending != null) emit(prefilled(state, pending));
    await _readWait();
  }

  /// The form's state once the pending sign-in is read: its provider, and
  /// the email where that is the account's own.
  LinkAccountState prefilled(
    LinkAccountState base,
    PendingSocialSignIn pending,
  );

  /// Records a new email. Ignored while the account's email is locked.
  void emailChanged(String value) {
    if (state.emailLocked) return;
    emit(_edited(state.copyWith(email: EmailInput.dirty(value))));
  }

  /// Records a new password; an earlier message no longer applies.
  void passwordChanged(String value) => emit(
    _edited(state.copyWith(password: RequiredPasswordInput.dirty(value))),
  );

  /// The student left [field]: its message may show from now on.
  void fieldLeft(LinkField field) {
    if (state.touched.contains(field)) return;
    emit(state.copyWith(touched: {...state.touched, field}));
  }

  /// Links the provider to the account of the typed password (and email).
  Future<void> submit() async {
    if (_running || state.isBusy || state.isWaiting) return;
    emit(state.copyWith(touched: LinkField.values.toSet()));
    if (!state.canSubmit) return;
    if (!state.emailLocked && state.email.isNotValid) return;

    _running = true;
    try {
      if (await _isOffline()) {
        emit(_failed(LinkError.offline));
        return;
      }
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.inProgress,
          error: null,
          wrongPassword: false,
        ),
      );
      final result = await _link(
        LinkSocialAccountParams(
          password: state.password.value,
          email: state.emailLocked ? null : state.email.normalized,
        ),
      );
      if (isClosed) return;
      emit(_onResult(result));
      // This failure may be the fifth, which starts the wait.
      if (state.wrongPassword) await _readWait();
    } finally {
      _running = false;
    }
  }

  /// The "continue with the provider again" action after the token expired
  /// (the spec's "Waiting too long"): asks the provider again, keeps what
  /// was typed and sends it once the provider answers.
  Future<void> continueWithProvider() async {
    if (_running || state.isBusy) return;
    _running = true;
    try {
      if (await _isOffline()) {
        emit(_failed(LinkError.offline));
        return;
      }
      emit(state.copyWith(switching: true, error: null));
      final result = await _signIn(
        SocialSignInParams(
          provider: state.provider,
          returnTo: _getPending()?.returnTo,
        ),
      );
      if (isClosed) return;
      await _afterProvider(result);
    } finally {
      _running = false;
    }
  }

  /// "Forgot password?": drops the pending sign-in and signs out of the
  /// provider, then tells the page to open the recovery. The student links
  /// again with the provider once the password is reset (FR spec US3 #5).
  Future<void> forgotPassword() => _leaveWith(LinkExit.forgotPassword);

  /// Cancel or back (FR-016): drops the pending sign-in, signs out of the
  /// provider and tells the page to close. Nothing was linked.
  Future<void> leave() => _leaveWith(LinkExit.left);

  Future<void> _leaveWith(LinkExit exit) async {
    if (_running || state.isBusy) return;
    await _discard();
    if (isClosed) return;
    emit(state.copyWith(exit: exit));
  }

  Future<void> _afterProvider(ProviderSignInResult result) async {
    switch (result) {
      case ProviderCancelled():
        // Nothing changed: the form is as it was.
        emit(state.copyWith(switching: false));
      case ProviderFailed():
        emit(state.copyWith(switching: false, error: LinkError.providerFailed));
      case ProviderSignedIn(:final session):
        // The provider account has a student account after all.
        await _discard();
        if (isClosed) return;
        emit(
          state.copyWith(
            switching: false,
            session: session,
            exit: LinkExit.signedIn,
          ),
        );
      case ProviderNeedsAccount():
        emit(
          state.copyWith(switching: false, exit: LinkExit.completeAccount),
        );
      case ProviderNeedsLink():
        final pending = _getPending();
        if (pending == null) {
          emit(state.copyWith(switching: false));
          return;
        }
        final fresh = prefilled(state.copyWith(switching: false), pending);
        // The provider may have been asked for another account: its email
        // replaces the form's and the password is typed again. The same one
        // carries on where the student left off.
        if (fresh.email.normalized != state.email.normalized) {
          emit(
            fresh.copyWith(
              password: const RequiredPasswordInput.pure(),
              status: FormzSubmissionStatus.initial,
              wrongPassword: false,
              expired: false,
            ),
          );
          return;
        }
        emit(
          fresh.copyWith(expired: false, status: FormzSubmissionStatus.initial),
        );
        _running = false;
        if (state.canSubmit) await submit();
    }
  }

  LinkAccountState _onResult(Either<Failure, LinkOutcome> result) =>
      switch (result) {
        Right(value: LinkSignedIn(:final session)) => state.copyWith(
          status: FormzSubmissionStatus.success,
          session: session,
          exit: LinkExit.signedIn,
        ),
        // The password is cleared and the email kept to fix a typo (A.20).
        Right(value: LinkWrongPassword()) => state.copyWith(
          status: FormzSubmissionStatus.failure,
          wrongPassword: true,
          password: const RequiredPasswordInput.pure(),
          touched: {...state.touched}..remove(LinkField.password),
        ),
        Right(value: LinkLinkedElsewhere()) => _failed(
          LinkError.linkedElsewhere,
        ),
        // The token was refused, usually because it expired while the
        // student typed: the form is kept and the provider is asked again.
        Right(value: LinkRefused()) => state.copyWith(
          status: FormzSubmissionStatus.failure,
          expired: true,
        ),
        Right(value: LinkAlreadyLinked()) => _failed(LinkError.general),
        Left(value: final failure) => _failed(_errorOf(failure)),
      };

  LinkAccountState _failed(LinkError error) =>
      state.copyWith(status: FormzSubmissionStatus.failure, error: error);

  static LinkError _errorOf(Failure failure) => switch (failure) {
    NetworkFailure() => LinkError.offline,
    TimeoutFailure() => LinkError.timeout,
    _ => LinkError.general,
  };

  // An edit clears the messages about the values sent, except while
  // waiting: the countdown is what explains the disabled button.
  LinkAccountState _edited(LinkAccountState next) => next.copyWith(
    error: next.isWaiting ? next.error : null,
    wrongPassword: next.isWaiting && next.wrongPassword,
    status: next.status.isFailure && !next.isWaiting
        ? FormzSubmissionStatus.initial
        : next.status,
  );

  // An unreadable status is not "offline": the request decides.
  Future<bool> _isOffline() async {
    final connectivity = await _getConnectivity(const NoParams());
    return switch (connectivity) {
      Right(value: ConnectivityStatus.offline) => true,
      _ => false,
    };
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
