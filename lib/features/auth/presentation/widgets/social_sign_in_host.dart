import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Carries out what a Google or Apple sign-in decides, above Welcome, Sign
/// in or Create account (spec 009, US1).
///
/// - a signed-in student is reported to `AuthBloc`; the router's guard (and
///   `AuthScreenExit` on a pushed screen) then leaves for the return
///   location, as after a password sign-in. A new account never comes from
///   here: an unknown provider account goes through "Complete your
///   account" instead;
/// - a sign-in that needs more opens its screen through [onPending] and
///   frees the buttons at once, under that screen. It never waits for the
///   student to come back: a screen that replaces itself (go_router's
///   `pushReplacement`) never completes the push that opened it, which would
///   leave this page locked;
/// - the offline state of the cubit, which disables the buttons, ends when
///   the phone is back online.
///
/// It reads `SocialSignInCubit`, `AuthBloc` and `ConnectivityCubit` from
/// above.
class SocialSignInHost extends StatelessWidget {
  /// Creates the host around [child], the screen.
  const SocialSignInHost({
    required this.onPending,
    required this.child,
    super.key,
  });

  /// Opens the screen of [SocialPendingStep] and returns once it has asked
  /// for it. It returns nothing, so the host can't wait on that screen.
  final void Function(SocialPendingStep step) onPending;

  /// The screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SocialSignInCubit, SocialSignInState>(
          listener: (context, state) {
            switch (state) {
              case SocialSignInDone(:final session):
                context.read<AuthBloc>().add(AuthEvent.signedIn(session));
              case SocialSignInPending(:final step):
                _open(context, step);
              case SocialSignInIdle() ||
                  SocialSignInInProgress() ||
                  SocialSignInDisabled() ||
                  SocialSignInErrored():
                break;
            }
          },
        ),
        BlocListener<ConnectivityCubit, ConnectivityState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == ConnectivityStatus.online,
          listener: (context, _) {
            final cubit = context.read<SocialSignInCubit>();
            if (cubit.state is SocialSignInDisabled) cubit.reset();
          },
        ),
      ],
      child: child,
    );
  }

  void _open(BuildContext context, SocialPendingStep step) {
    final cubit = context.read<SocialSignInCubit>();
    onPending(step);
    // The screen is on its way and covers this page from the next frame, the
    // same one that shows these controls as on again.
    cubit.reset();
  }
}
