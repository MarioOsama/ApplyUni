import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_state.dart';
import 'package:flutter/material.dart';

/// The note at the top of Sign in: the session ended (A.10), or the
/// account was created or its password reset but the sign-in failed.
///
/// It is announced when the screen opens, as the design's `role="status"`.
class SignInBannerView extends StatelessWidget {
  /// Creates the note for [banner].
  const SignInBannerView({required this.banner, super.key});

  /// Which note to show.
  final SignInBanner banner;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      liveRegion: true,
      child: switch (banner) {
        SignInBanner.expired => AppBanner.tint(
          icon: AppIcons.clock,
          title: l10n.signInExpiredBannerTitle,
          body: l10n.signInExpiredBannerBody,
        ),
        SignInBanner.accountCreated => AppBanner.tint(
          icon: AppIcons.badgeCheck,
          body: l10n.signInAccountCreatedBanner,
        ),
        SignInBanner.passwordUpdated => AppBanner.tint(
          icon: AppIcons.badgeCheck,
          body: l10n.signInPasswordUpdatedBanner,
        ),
      },
    );
  }
}
