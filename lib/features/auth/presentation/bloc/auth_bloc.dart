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
/// arrive, and saving re-arms the expiry latch.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  /// Creates the bloc in [initial], the state found at launch.
  AuthBloc({required AuthState initial}) : super(initial) {
    on<AuthSignedIn>(_onSignedIn);
    on<AuthAccountCreated>(_onAccountCreated);
    on<AuthCreatedButSignInFailed>(_onCreatedButSignInFailed);
    on<AuthWelcomeAcknowledged>(_onWelcomeAcknowledged);
    on<AuthSignInNoticeShown>(_onSignInNoticeShown);
  }

  void _onSignedIn(AuthSignedIn event, Emitter<AuthState> emit) {
    if (state.isSignedIn) return;
    emit(AuthState.authenticated(student: event.session.student));
  }

  void _onAccountCreated(AuthAccountCreated event, Emitter<AuthState> emit) {
    if (state.isSignedIn) return;
    emit(
      AuthState.authenticated(
        student: event.session.student,
        isNewAccount: true,
      ),
    );
  }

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
}
