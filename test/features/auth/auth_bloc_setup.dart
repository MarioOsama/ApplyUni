import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/watch_session_expiry_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import 'auth_samples.dart';

/// A repository that never expires the session, clears and signs out
/// without a fuss and takes every sign-in as the returning student.
MockAuthRepository quietAuthRepository() {
  registerFallbackValue(sampleSession);
  final repository = MockAuthRepository();
  when(() => repository.sessionExpired).thenAnswer((_) => const Stream.empty());
  when(repository.expireSession).thenAnswer((_) async {});
  when(repository.signOut).thenAnswer((_) async {});
  when(
    () => repository.isReturningStudent(any()),
  ).thenAnswer((_) async => true);
  return repository;
}

/// Preferences whose guest-mode and change-password count writes succeed.
MockAuthPreferencesRepository quietAuthPreferences() {
  final preferences = MockAuthPreferencesRepository();
  when(preferences.continueAsGuest).thenAnswer((_) async {});
  when(preferences.leaveGuestMode).thenAnswer((_) async {});
  when(preferences.clearChangeAttempts).thenAnswer((_) async {});
  return preferences;
}

/// An [AuthBloc] in [initial] over [repository]'s and [preferences]' use
/// cases, by default [quietAuthRepository] and [quietAuthPreferences].
AuthBloc testAuthBloc(
  AuthState initial, {
  AuthRepository? repository,
  AuthPreferencesRepository? preferences,
}) {
  final auth = repository ?? quietAuthRepository();
  final prefs = preferences ?? quietAuthPreferences();
  return AuthBloc(
    initial: initial,
    watchSessionExpiry: WatchSessionExpiryUseCase(auth),
    expireSession: ExpireSessionUseCase(auth, prefs),
    checkReturningStudent: CheckReturningStudentUseCase(auth),
    signOut: SignOutUseCase(auth, prefs),
    continueAsGuest: ContinueAsGuestUseCase(prefs),
  );
}
