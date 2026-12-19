import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/event_transformers.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/watch_session_expiry_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'auth_event.dart';
export 'auth_state.dart';

/// The app's session: one of the two global blocs, provided above the
/// router (CLAUDE.md §4, data-model §7).
///
/// Pages report what happened (a sign-in, a new account); the bloc decides
/// the state and the router's guard follows it. Every handler checks the
/// current state first, so a repeated event does nothing.
///
/// The session itself is saved by the repository before these events
/// arrive, and saving re-arms the expiry latch. The bloc listens for the
/// server rejecting the session from its creation until [close].
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  /// Creates the bloc in [initial], the state found at launch.
  AuthBloc({
    required AuthState initial,
    required WatchSessionExpiryUseCase watchSessionExpiry,
    required ExpireSessionUseCase expireSession,
    required CheckReturningStudentUseCase checkReturningStudent,
    required SignOutUseCase signOut,
    required ContinueAsGuestUseCase continueAsGuest,
  }) : _expireSession = expireSession,
       _checkReturningStudent = checkReturningStudent,
       _signOut = signOut,
       _continueAsGuest = continueAsGuest,
       super(initial) {
    on<AuthSignedIn>(_onSignedIn, transformer: sequential());
    on<AuthAccountCreated>(_onAccountCreated, transformer: sequential());
    on<AuthCreatedButSignInFailed>(_onCreatedButSignInFailed);
    on<AuthPasswordResetButSignInFailed>(
      _onPasswordResetButSignInFailed,
      transformer: sequential(),
    );
    on<AuthWelcomeAcknowledged>(_onWelcomeAcknowledged);
    on<AuthSignInNoticeShown>(_onSignInNoticeShown);
    on<AuthGuestRequested>(_onGuestRequested, transformer: sequential());
    on<AuthSignOutRequested>(_onSignOutRequested, transformer: sequential());
    on<AuthAccountDeleted>(_onAccountDeleted, transformer: sequential());
    on<AuthSessionExpired>(_onSessionExpired, transformer: sequential());
    _expiry = watchSessionExpiry(
      const NoParams(),
    ).listen((_) => add(const AuthEvent.sessionExpired()));
  }

  final ExpireSessionUseCase _expireSession;
  final CheckReturningStudentUseCase _checkReturningStudent;
  final SignOutUseCase _signOut;
  final ContinueAsGuestUseCase _continueAsGuest;
  late final StreamSubscription<void> _expiry;

  // Set while a sign-out or an expiry ends the session. They are different
  // event types, so the sequential transformers don't order them against
  // each other, and both would pass the signed-in check while the first
  // one waits (spec edge case "two sign-outs at once").
  bool _ending = false;

  Future<void> _onSignedIn(AuthSignedIn event, Emitter<AuthState> emit) async {
    if (state.isSignedIn) return;
    emit(
      AuthState.authenticated(
        student: event.session.student,
        returnAllowed: await _isReturningStudent(event.session),
      ),
    );
  }

  // A new account never matches the marker of a session that expired, so it
  // doesn't return to that student's screen (FR-028), and the marker is
  // used up.
  Future<void> _onAccountCreated(
    AuthAccountCreated event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isSignedIn) return;
    emit(
      AuthState.authenticated(
        student: event.session.student,
        isNewAccount: true,
        returnAllowed: await _isReturningStudent(event.session),
      ),
    );
  }

  /// The use case never fails; a Left would allow the return, as no marker
  /// does.
  Future<bool> _isReturningStudent(Session session) async =>
      (await _checkReturningStudent(session)).getOrElse((_) => true);

  void _onCreatedButSignInFailed(
    AuthCreatedButSignInFailed event,
    Emitter<AuthState> emit,
  ) {
    if (state.isSignedIn) return;
    emit(
      AuthState.unauthenticated(
        reason: UnauthReason.accountCreated,
        prefillEmail: event.email,
      ),
    );
  }

  // Signed in (the own-account reset, FR-027): the old session ends as a
  // sign-out does, the device cleared first. A guest or a signed-out
  // student has no session to end; the reset already left guest mode.
  // Either way Sign in opens with the email and the note (FR-019).
  Future<void> _onPasswordResetButSignInFailed(
    AuthPasswordResetButSignInFailed event,
    Emitter<AuthState> emit,
  ) async {
    final next = AuthState.unauthenticated(
      reason: UnauthReason.passwordReset,
      prefillEmail: event.email,
    );
    if (state.isSignedIn) {
      return _endSession(emit, () => _signOut(const NoParams()), next);
    }
    if (!_ending) emit(next);
  }

  void _onWelcomeAcknowledged(
    AuthWelcomeAcknowledged event,
    Emitter<AuthState> emit,
  ) {
    if (state case final Authenticated current when current.isNewAccount) {
      emit(current.copyWith(isNewAccount: false));
    }
  }

  // Each notice shows once (spec edge cases): the reason, and the prefill
  // that goes with it, are dropped once a Sign in (or, for a deleted
  // account, Welcome) has them.
  void _onSignInNoticeShown(
    AuthSignInNoticeShown event,
    Emitter<AuthState> emit,
  ) {
    if (state case Unauthenticated(
      reason: UnauthReason.expired ||
          UnauthReason.accountCreated ||
          UnauthReason.passwordReset ||
          UnauthReason.accountDeleted,
    )) {
      emit(const AuthState.unauthenticated());
    }
  }

  // Guest mode is saved before the state changes, so a relaunch right after
  // still opens as a guest (FR-039). Only a signed-out student can become
  // one: a guest already is, and a signed-in student has an account.
  Future<void> _onGuestRequested(
    AuthGuestRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is! Unauthenticated) return;
    await _continueAsGuest(const NoParams());
    // A sign-in that finished meanwhile wins.
    if (state is Unauthenticated) emit(const AuthState.guest());
  }

  // The device is cleared before the state changes (FR-024); the logout
  // request goes out after, and nothing waits for it.
  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) => _endSession(
    emit,
    () => _signOut(const NoParams()),
    const AuthState.unauthenticated(reason: UnauthReason.signedOut),
  );

  // The repository already cleared the device and left the provider, and the
  // account is gone, so there is nothing to clear and no logout to send
  // (spec 009 R10).
  Future<void> _onAccountDeleted(
    AuthAccountDeleted event,
    Emitter<AuthState> emit,
  ) => _endSession(
    emit,
    () async => null,
    const AuthState.unauthenticated(reason: UnauthReason.accountDeleted),
  );

  // The session is cleared before the state changes, so nothing is sent on
  // the rejected token once the guard has left the screen. A guest or a
  // signed-out student has no session to end.
  Future<void> _onSessionExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) => _endSession(
    emit,
    () => _expireSession(const NoParams()),
    const AuthState.unauthenticated(reason: UnauthReason.expired),
  );

  /// Ends a signed-in session once: [clear] runs, then [next] is emitted.
  /// Anything else that ends it meanwhile, or after, is ignored.
  Future<void> _endSession(
    Emitter<AuthState> emit,
    Future<Object?> Function() clear,
    AuthState next,
  ) async {
    if (!state.isSignedIn || _ending) return;
    _ending = true;
    try {
      await clear();
      emit(next);
    } finally {
      _ending = false;
    }
  }

  @override
  Future<void> close() async {
    // First, so a late expiry can't add to a closed bloc.
    await _expiry.cancel();
    return super.close();
  }
}
