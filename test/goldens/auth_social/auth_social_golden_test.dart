/// Golden tests for the Google and Apple sign-in frames (spec 009, T033):
/// A.1 Welcome, A.3 Create account, A.5 Sign in, A.16 signing in with Apple,
/// A.21 the refusal banner and A.22 offline. EN and AR at 402 x 874 @1.0 and
/// 360 x 640 @1.3.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_social_golden_helpers.dart';

void main() {
  setUpAll(initGolden);

  const idle = SocialSignInState.idle();

  goldenMatrix('a1_welcome', (tester, locale, layout) async {
    await pumpSocialGolden(
      tester,
      GoldenPage.welcome,
      idle,
      locale: locale,
      layout: layout,
    );
  });

  goldenMatrix('a3_create_account', (tester, locale, layout) async {
    await pumpSocialGolden(
      tester,
      GoldenPage.createAccount,
      idle,
      locale: locale,
      layout: layout,
    );
  });

  goldenMatrix('a5_sign_in', (tester, locale, layout) async {
    await pumpSocialGolden(
      tester,
      GoldenPage.signIn,
      idle,
      locale: locale,
      layout: layout,
    );
  });

  goldenMatrix('a16_busy', (tester, locale, layout) async {
    await pumpSocialGolden(
      tester,
      GoldenPage.signIn,
      const SocialSignInState.inProgress(SocialProvider.apple),
      locale: locale,
      layout: layout,
      settle: false,
    );
  });

  goldenMatrix('a21_refusal', (tester, locale, layout) async {
    await pumpSocialGolden(
      tester,
      GoldenPage.signIn,
      const SocialSignInState.error(
        SocialSignInError.failed,
        provider: SocialProvider.apple,
      ),
      locale: locale,
      layout: layout,
    );
  });

  goldenMatrix('a22_offline', (tester, locale, layout) async {
    await pumpSocialGolden(
      tester,
      GoldenPage.signIn,
      const SocialSignInState.disabled(),
      locale: locale,
      layout: layout,
    );
  });
}
