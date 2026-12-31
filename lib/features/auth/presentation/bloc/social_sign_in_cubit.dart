import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'social_sign_in_state.dart';

/// Runs the Google and Apple sign-in of Welcome, Sign in and Create account
/// (spec 009, US1; data-model "State transitions").
///
/// One flow at a time: a tap while one runs, or while the screen is handing
/// over, does nothing (FR-003). Closing the provider's sheet returns to
/// [SocialSignInIdle] and shows nothing (FR-004). On [SocialSignInDone] the
/// page reports the session to `AuthBloc`; on [SocialSignInPending] it opens
/// the next route, whose pending sign-in is already stored. A guest's `from`
/// and spec 006's selection are not touched here.
class SocialSignInCubit extends Cubit<SocialSignInState> {
  /// Creates the cubit.
  SocialSignInCubit({
    required SocialSignInUseCase signIn,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _signIn = signIn,
       _getConnectivity = getConnectivity,
       super(const SocialSignInState.idle());

  final SocialSignInUseCase _signIn;
  final GetConnectivityStatusUseCase _getConnectivity;

  // Set before the first await, so two taps in the same frame see it; the
  // state only changes after the connectivity check.
  bool _running = false;

  /// The providers this phone offers: Google everywhere, Apple on iPhone.
  List<SocialProvider> get available => _signIn.available;

  /// Signs in with [provider]. [returnTo] is a guest's `from`, kept for the
  /// screens that finish the sign-in.
  Future<void> signIn(SocialProvider provider, {String? returnTo}) async {
    if (_running || state.isBusy) return;
    _running = true;
    try {
      final connectivity = await _getConnectivity(const NoParams());
      if (isClosed) return;
      // An unreadable status is not "offline": the request decides.
      if (connectivity case Right(value: ConnectivityStatus.offline)) {
        emit(const SocialSignInState.disabled());
        return;
      }

      emit(SocialSignInState.inProgress(provider));
      final result = await _signIn(
        SocialSignInParams(provider: provider, returnTo: returnTo),
      );
      if (isClosed) return;
      emit(_stateOf(result, provider));
    } finally {
      _running = false;
    }
  }

  /// Back to [SocialSignInIdle], so the buttons are enabled again. The page
  /// calls it as soon as it has opened the screen of a [SocialSignInPending],
  /// without waiting for the student to come back, and when the phone is
  /// back online after [SocialSignInDisabled]. It does nothing while a
  /// sign-in runs.
  void reset() {
    if (_running) return;
    emit(const SocialSignInState.idle());
  }

  SocialSignInState _stateOf(
    ProviderSignInResult result,
    SocialProvider tapped,
  ) => switch (result) {
    ProviderSignedIn(:final session) => SocialSignInState.done(session),
    ProviderCancelled() => const SocialSignInState.idle(),
    ProviderNeedsAccount() => const SocialSignInState.pending(
      SocialPendingStep.completeAccount,
    ),
    ProviderNeedsLink() => const SocialSignInState.pending(
      SocialPendingStep.linkAccount,
    ),
    ProviderFailed(:final reason) => _errorOf(reason, tapped),
  };

  SocialSignInState _errorOf(
    SocialSignInFailure reason,
    SocialProvider tapped,
  ) => switch (reason) {
    SocialSignInFailure.network => SocialSignInState.error(
      SocialSignInError.offline,
      provider: tapped,
    ),
    SocialSignInFailure.studentsOnly => SocialSignInState.error(
      SocialSignInError.studentsOnly,
      provider: tapped,
    ),
    SocialSignInFailure.otherAccountExists => SocialSignInState.error(
      SocialSignInError.otherAccountExists,
      provider: tapped,
      otherMethod: _otherMethod(tapped),
    ),
    SocialSignInFailure.timeout ||
    SocialSignInFailure.refused ||
    SocialSignInFailure.unavailable ||
    SocialSignInFailure.server ||
    SocialSignInFailure.unknown => SocialSignInState.error(
      SocialSignInError.failed,
      provider: tapped,
    ),
  };

  /// The method the student most likely used before: with one account per
  /// email (research R8) and two providers, the other one. It is not read
  /// from the phone's record, which is keyed by account and no account is
  /// known while signed out. Null where this phone can't offer it, as Apple
  /// on Android, so the message never names a button that isn't there.
  SocialProvider? _otherMethod(SocialProvider tapped) {
    final other = switch (tapped) {
      SocialProvider.google => SocialProvider.apple,
      SocialProvider.apple => SocialProvider.google,
    };
    return available.contains(other) ? other : null;
  }
}
