import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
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
  }) : _expireSession = expireSession,
       _checkReturningStudent = checkReturningStudent,
       super(initial) {
    on<AuthSignedIn>(_onSignedIn, transformer: _sequential());
    on<AuthAccountCreated>(_onAccountCreated, transformer: _sequential());
    on<AuthCreatedButSignInFailed>(_onCreatedButSignInFailed);
    on<AuthWelcomeAcknowledged>(_onWelcomeAcknowledged);
    on<AuthSignInNoticeShown>(_onSignInNoticeShown);
    on<AuthSessionExpired>(_onSessionExpired, transformer: _sequential());
    _expiry = watchSessionExpiry(
      const NoParams(),
    ).listen((_) => add(const AuthEvent.sessionExpired()));
  }

  final ExpireSessionUseCase _expireSession;
  final CheckReturningStudentUseCase _checkReturningStudent;
  late final StreamSubscription<void> _expiry;

  /// Handles one event of a type at a time. The default runs them
  /// concurrently, and a repeat would then pass a handler's state check
  /// while the first one waits (data-model §7). It is what
  /// `bloc_concurrency`'s `sequential()` does; that package isn't approved.
  static EventTransformer<E> _sequential<E>() =>
      (events, mapper) => events.asyncExpand(mapper);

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

  void _onWelcomeAcknowledged(
    AuthWelcomeAcknowledged event,
    Emitter<AuthState> emit,
  ) {
    if (state case final Authenticated current when current.isNewAccount) {
      emit(current.copyWith(isNewAccount: false));
    }
  }

  // Each notice shows once (spec edge cases): the reason, and the prefill
  // that goes with it, are dropped once a Sign in has them.
  void _onSignInNoticeShown(
    AuthSignInNoticeShown event,
    Emitter<AuthState> emit,
  ) {
    if (state case Unauthenticated(
      reason: UnauthReason.expired || UnauthReason.accountCreated,
    )) {
      emit(const AuthState.unauthenticated());
    }
  }

  // The session is cleared before the state changes, so nothing is sent on
  // the rejected token once the guard has left the screen. A guest or a
  // signed-out student has no session to end.
  Future<void> _onSessionExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    if (!state.isSignedIn) return;
    await _expireSession(const NoParams());
    emit(const AuthState.unauthenticated(reason: UnauthReason.expired));
  }

  @override
  Future<void> close() async {
    // First, so a late expiry can't add to a closed bloc.
    await _expiry.cancel();
    return super.close();
  }
}
