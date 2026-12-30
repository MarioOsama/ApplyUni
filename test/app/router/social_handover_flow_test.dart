// Welcome, Sign in and Create account hand a Google sign-in over to the screen
// it needs next, and stay usable however the student comes back (audit
// A-171). Over the real app: its router, cubits, pending store and
// repository; only the provider plugin and the server are fake.
//
// The case that broke: a screen that replaces itself (`pushReplacement`)
// never completes the future of the push that opened it, so nothing may wait
// on that future to free the page below.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/complete_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/how_it_works_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_existing_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/auth/auth_api_harness.dart';
import '../../features/auth/auth_app_harness.dart';
import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fake_social_auth_service.dart';

final AppLocalizationsEn _l10n = AppLocalizationsEn();

/// A captured reply of `test/fixtures/api/social/`.
FakeResponse _reply(String name) {
  final captured =
      jsonDecode(File('test/fixtures/api/social/$name.json').readAsStringSync())
          as Map<String, Object?>;
  return FakeResponse.json(
    captured['body'],
    statusCode: captured['status']! as int,
  );
}

/// A screen with the provider buttons, and how a student reaches it with a
/// screen below to go back to (Welcome is the root and has none).
typedef _Origin = ({
  String name,
  Type page,
  bool onboardingSeen,
  Future<void> Function(WidgetTester tester) open,
  Type? below,
});

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final _Origin _welcome = (
  name: 'Welcome',
  page: WelcomePage,
  onboardingSeen: false,
  open: (_) async {},
  below: null,
);

final _Origin _signIn = (
  name: 'Sign in',
  page: SignInPage,
  onboardingSeen: false,
  open: (tester) async =>
      _tapVisible(tester, find.text(_l10n.signUpSignInLink)),
  below: WelcomePage,
);

final _Origin _createAccount = (
  name: 'Create account',
  page: SignUpPage,
  onboardingSeen: false,
  open: (tester) async {
    await _tapVisible(tester, find.text(_l10n.welcomeStart));
    await _tapVisible(tester, find.text(_l10n.howItWorksContinue));
  },
  below: HowItWorksPage,
);

void main() {
  late AuthApiHarness api;
  late FakeSocialAuthService provider;

  setUp(() async {
    api = AuthApiHarness();
    // Registered first, so the app's own registration skips the plugin.
    provider = FakeSocialAuthService();
    sl.registerSingleton<SocialAuthService>(provider);
    await registerAuthApp(api);
  });

  /// The next `Auth/social-login` answers with the captured [fixture].
  void serverAnswers(String fixture) =>
      api.adapter.onPath(ApiEndpoints.authSocialLogin, _reply(fixture));

  final google = find.byWidgetPredicate(
    (w) => w is AppProviderButton && w.provider == SocialProvider.google,
  );

  /// Taps Google, the provider and the server answering with [fixture].
  Future<void> continueWithGoogle(WidgetTester tester, String fixture) async {
    provider.queueSignedIn();
    serverAnswers(fixture);
    await _tapVisible(tester, google);
  }

  Future<void> openOrigin(WidgetTester tester, _Origin origin) async {
    await bootAuthApp(tester, onboardingSeen: origin.onboardingSeen);
    await origin.open(tester);
    expect(find.byType(origin.page), findsOneWidget);
  }

  /// The app bar's back.
  Future<void> back(WidgetTester tester) =>
      _tapVisible(tester, find.bySemanticsLabel(_l10n.actionBack));

  /// [origin] is back on top and nothing of it is off: the provider button
  /// is enabled and opens Complete your account again, and the system back
  /// leaves the page.
  Future<void> expectUsable(WidgetTester tester, _Origin origin) async {
    expect(find.byType(origin.page), findsOneWidget);
    expect(
      tester.widget<AppProviderButton>(google).onPressed,
      isNotNull,
      reason: '${origin.name}: the Google button stayed off',
    );

    await continueWithGoogle(
      tester,
      'social_login_registration_required_200',
    );
    expect(
      find.byType(CompleteAccountPage),
      findsOneWidget,
      reason: '${origin.name}: a second tap must open it again',
    );
    await back(tester);
    expect(find.byType(origin.page), findsOneWidget);

    final below = origin.below;
    if (below == null) {
      // Welcome's own way on.
      await _tapVisible(tester, find.text(_l10n.welcomeStart));
      expect(
        find.byType(HowItWorksPage),
        findsOneWidget,
        reason: 'Start exploring stayed off',
      );
    } else {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byType(below),
        findsOneWidget,
        reason: '${origin.name}: the system back was still blocked',
      );
    }
  }

  for (final origin in [_createAccount, _welcome, _signIn]) {
    testWidgets('${origin.name}: Complete your account, "Link it instead", '
        'then back leaves the page usable', (tester) async {
      await openOrigin(tester, origin);
      await continueWithGoogle(
        tester,
        'social_login_registration_required_200',
      );
      expect(find.byType(CompleteAccountPage), findsOneWidget);

      await _tapVisible(
        tester,
        find.text(_l10n.completeAccountLinkInstead),
      );
      expect(find.byType(LinkExistingPage), findsOneWidget);
      await back(tester);

      await expectUsable(tester, origin);
    });
  }

  testWidgets('Create account: Complete your account finds an account to '
      'link, then back leaves the page usable', (tester) async {
    await openOrigin(tester, _createAccount);
    await continueWithGoogle(tester, 'social_login_registration_required_200');

    // "Use another account": that one has a password account.
    provider.queueSignedIn();
    serverAnswers('social_login_link_required_200');
    await _tapVisible(tester, find.text(_l10n.completeAccountUseAnother));
    expect(find.byType(LinkAccountPage), findsOneWidget);
    await back(tester);

    await expectUsable(tester, _createAccount);
  });

  testWidgets('Create account: Link account, "Forgot password?", then back '
      'leaves the page usable', (tester) async {
    await openOrigin(tester, _createAccount);
    await continueWithGoogle(tester, 'social_login_link_required_200');
    expect(find.byType(LinkAccountPage), findsOneWidget);

    await _tapVisible(tester, find.text(_l10n.signInForgotPassword));
    expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
    await back(tester);

    await expectUsable(tester, _createAccount);
  });

  testWidgets('Create account: Link account turns into Complete your account, '
      'then back leaves the page usable', (tester) async {
    await openOrigin(tester, _createAccount);
    await continueWithGoogle(tester, 'social_login_link_required_200');
    expect(find.byType(LinkAccountPage), findsOneWidget);

    // The token is refused, so the provider is asked again, and this time
    // no account has it.
    api.adapter.onPath(
      ApiEndpoints.authSocialLink,
      _reply('social_link_invalid_token_400'),
    );
    await tester.enterText(find.byType(TextField).last, 'pw');
    await tester.pump();
    await _tapVisible(tester, find.text(_l10n.linkAccountButton));
    await continueWithGoogle(tester, 'social_login_registration_required_200');
    expect(find.byType(CompleteAccountPage), findsOneWidget);
    await back(tester);

    await expectUsable(tester, _createAccount);
  });

  testWidgets('Create account: Complete your account, then back, leaves the '
      'page usable', (tester) async {
    await openOrigin(tester, _createAccount);
    await continueWithGoogle(tester, 'social_login_registration_required_200');
    expect(find.byType(CompleteAccountPage), findsOneWidget);
    await back(tester);

    await expectUsable(tester, _createAccount);
  });

  testWidgets('a second tap while the next screen is opening starts nothing', (
    tester,
  ) async {
    await openOrigin(tester, _createAccount);
    final answer = Completer<void>();
    provider
      ..gate = answer.future
      ..queueSignedIn();
    serverAnswers('social_login_registration_required_200');
    await tester.ensureVisible(google);
    await tester.pumpAndSettle();
    final button = tester.getCenter(google);
    await tester.tapAt(button);
    await tester.pump();

    answer.complete();
    // Frame by frame, tapping where the button was until the next screen
    // shows, then once more on it.
    for (var i = 0; i < 100; i++) {
      if (find.byType(CompleteAccountPage).evaluate().isNotEmpty) break;
      await tester.tapAt(button);
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(find.byType(CompleteAccountPage), findsOneWidget);
    await tester.tapAt(button);
    await tester.pumpAndSettle();

    expect(provider.signInCalls, hasLength(1));
    expect(find.byType(CompleteAccountPage), findsOneWidget);
    await back(tester);
    expect(find.byType(SignUpPage), findsOneWidget);
  });
}
