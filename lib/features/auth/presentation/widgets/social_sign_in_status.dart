import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What Welcome, Sign in and Create account need to know about the Google and
/// Apple sign-in to draw themselves (spec 009, A.16, A.21, A.22): the
/// cubit's state and whether the phone is online.
class SocialSignInStatus {
  /// Creates the status of [state] with the phone [online] or not.
  const SocialSignInStatus({required this.state, required this.online});

  /// Reads both cubits from above [context], rebuilding it when either
  /// changes.
  factory SocialSignInStatus.of(BuildContext context) => SocialSignInStatus(
    state: context.watch<SocialSignInCubit>().state,
    online:
        context.watch<ConnectivityCubit>().state.status ==
        ConnectivityStatus.online,
  );

  /// The cubit's state.
  final SocialSignInState state;

  /// Whether the phone has a network (`ConnectivityCubit`).
  final bool online;

  /// The provider whose sheet or request is open: its button shows a
  /// spinner (A.16).
  SocialProvider? get busyProvider => switch (state) {
    SocialSignInInProgress(:final provider) => provider,
    _ => null,
  };

  /// Whether the form and every other control are disabled (A.16).
  bool get locksForm => state.locksForm;

  /// Whether the offline bar shows (A.22): the phone has no network, or the
  /// cubit says so.
  bool get offline => !online || socialOffline;

  /// Whether the provider buttons are disabled for lack of a network
  /// (FR-009, A.22). A request that could not be sent shows the bar but
  /// leaves the buttons enabled, to try again.
  bool get buttonsOffline => !online || state is SocialSignInDisabled;

  /// Whether the cubit itself reported the lack of a network: it found the
  /// phone offline before a tap, or the request could not be sent.
  bool get socialOffline => switch (state) {
    SocialSignInDisabled() => true,
    SocialSignInErrored(reason: SocialSignInError.offline) => true,
    _ => false,
  };

  /// The refusal to show under the title (A.21), or null. An offline failure
  /// is the offline bar's (A.22), not this one's.
  SocialSignInErrored? get refusal => switch (state) {
    SocialSignInErrored(reason: SocialSignInError.offline) => null,
    final SocialSignInErrored error => error,
    _ => null,
  };
}
