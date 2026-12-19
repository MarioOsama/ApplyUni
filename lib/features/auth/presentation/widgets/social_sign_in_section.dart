import 'dart:async';

import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_or_divider.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_buttons.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_sign_in_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Google and Apple buttons of Welcome, Sign in and Create account,
/// wired to `SocialSignInCubit` (spec 009, A.1/A.3/A.5), under an "or" line
/// where the frame draws one.
///
/// A tap starts the sign-in with the [returnTo] a guest came from. The
/// buttons are disabled while any sign-in runs (A.16), while the phone is
/// offline (A.22) and while the page's own form is being sent ([formBusy]).
/// It shows nothing when the phone offers no provider.
class SocialSignInSection extends StatelessWidget {
  /// Creates the section; [divider] draws the "or" line above the buttons,
  /// and [signUp] labels them "Sign up with …".
  const SocialSignInSection({
    this.divider = true,
    this.signUp = false,
    this.returnTo,
    this.formBusy = false,
    super.key,
  });

  /// Whether the "or" line goes above the buttons.
  final bool divider;

  /// Whether the labels read "Sign up with …" (Create account).
  final bool signUp;

  /// The location a guest came from, kept for the end of the sign-in.
  final String? returnTo;

  /// Whether the page's own form is being sent, which disables the buttons.
  final bool formBusy;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SocialSignInCubit>();
    final available = cubit.available;
    if (available.isEmpty) return const SizedBox.shrink();
    final status = SocialSignInStatus.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        if (divider) const AuthOrDivider(),
        SocialButtons(
          available: available,
          busyProvider: status.busyProvider,
          enabled: !status.buttonsOffline && !status.locksForm && !formBusy,
          signUp: signUp,
          onPressed: (provider) {
            // The keyboard would cover the sheet's return.
            FocusManager.instance.primaryFocus?.unfocus();
            unawaited(cubit.signIn(provider, returnTo: returnTo));
          },
        ),
      ],
    );
  }
}
