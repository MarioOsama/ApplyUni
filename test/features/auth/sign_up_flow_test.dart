import 'dart:convert';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fake_push_address_source.dart';
import 'auth_api_harness.dart';
import 'auth_app_harness.dart';
import 'auth_fixtures.dart';

const String _email = 'student+003@example.com';

/// Create account end to end (US1, T046), over the same real stack as
/// Sign in's: only the server (captured fixtures) and the device storage
/// are fake.
void main() {
  final l10n = AppLocalizationsEn();
  late AuthApiHarness api;
  late FakePushAddressSource push;

  setUp(() async {
    api = AuthApiHarness();
    // The notifications feature's job, here a fake: the push address a
    // sign-in carries (spec 008 T037).
    push = FakePushAddressSource();
    await registerAuthApp(api, pushAddressSource: push);
  });

  /// Boots on Sign in and follows its link to Create account.
  Future<GoRouter> openSignUp(WidgetTester tester) async {
    final router = await bootAuthApp(tester);
    final link = find.text(l10n.signInCreateAccountLink);
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.byType(SignUpPage), findsOneWidget);
    return router;
  }

  /// Fills the form, Egypt's +20 being the default code, and submits it.
  Future<void> createAccount(WidgetTester tester) async {
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'Test');
    await tester.enterText(fields.at(1), 'Student');
    await tester.enterText(fields.at(2), ' Student+003@Example.com ');
    await tester.enterText(fields.at(3), '10 0000 0000');
    await tester.enterText(fields.at(4), ' Pa55 word ');
    final button = find.widgetWithText(AppButton, l10n.signUpButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Map<String, Object?> bodyOf(String path) {
    final index = api.adapter.requests.indexWhere((r) => r.path == path);
    expect(index, isNot(-1), reason: 'no request to $path');
    return jsonDecode(utf8.decode(api.adapter.requestBodies[index]))
        as Map<String, Object?>;
  }

  testWidgets('creates the account, welcomes the student and opens Explore, '
      'with no way back to the auth screens', (tester) async {
    api.adapter
      ..onPath(ApiEndpoints.authCreate, authFakeResponse('create_success_200'))
      ..onPath(ApiEndpoints.authLogin, authFakeResponse('login_success_200'));
    final router = await openSignUp(tester);

    await createAccount(tester);

    expect(routerLocation(router), AppRoutes.accountCreatedPath);
    // The first name, from the signed-in session.
    expect(
      find.text(l10n.accountCreatedTitle(isolate('Test'))),
      findsOneWidget,
    );
    expect(router.canPop(), isFalse);
    verify(() => api.secureStorage.writeToken(fixtureToken));

    // The request: a student, with the email as the user name.
    final body = bodyOf(ApiEndpoints.authCreate);
    expect(body['userType'], 2);
    expect(body['email'], _email);
    expect(body['userName'], body['email']);
    expect(body['phoneNumber'], '+201000000000');
    expect(body['password'], ' Pa55 word ');
    // Then a sign-in with the same credentials.
    final login = bodyOf(ApiEndpoints.authLogin);
    expect((login['email'], login['password']), (_email, ' Pa55 word '));
    // The sign-in carries the push address and marks it as in use; the
    // create request does not (spec 008 R7).
    expect(login['deviceToken'], fakePushAddress);
    expect(body.containsKey('deviceToken'), isFalse);
    expect(push.events, ['address', 'mark']);

    // System back on Account created stays (FR-011).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AccountCreatedPage), findsOneWidget);

    final start = find.widgetWithText(AppButton, l10n.accountCreatedStart);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(routerLocation(router), AppRoutes.explorePath);
    expect(router.canPop(), isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(routerLocation(router), AppRoutes.explorePath);
    expect(find.byType(AccountCreatedPage), findsNothing);
    expect(find.byType(SignUpPage), findsNothing);
  });

  testWidgets('with no push address ready, the sign-in after the create '
      'goes without one and marks nothing', (tester) async {
    push.address = null;
    api.adapter
      ..onPath(ApiEndpoints.authCreate, authFakeResponse('create_success_200'))
      ..onPath(ApiEndpoints.authLogin, authFakeResponse('login_success_200'));
    final router = await openSignUp(tester);

    await createAccount(tester);

    expect(routerLocation(router), AppRoutes.accountCreatedPath);
    expect(bodyOf(ApiEndpoints.authLogin).containsKey('deviceToken'), isFalse);
    expect(push.events, ['address']);
  });

  testWidgets('an email that has an account shows the message under the '
      'email and stays', (tester) async {
    api.adapter.onPath(
      ApiEndpoints.authCreate,
      authFakeResponse('create_email_taken_400'),
    );
    final router = await openSignUp(tester);

    await createAccount(tester);

    expect(routerLocation(router), startsWith(AppRoutes.signUpPath));
    expect(find.text(l10n.signUpEmailTaken), findsOneWidget);
    expect(find.text(l10n.signUpEmailTakenAction), findsOneWidget);
    expect(api.adapter.requests, hasLength(1));
    verifyNever(() => api.secureStorage.writeToken(any()));
  });

  testWidgets('created, but the sign-in after it fails: Sign in opens with '
      'the email and the account-created note', (tester) async {
    api.adapter
      ..onPath(ApiEndpoints.authCreate, authFakeResponse('create_success_200'))
      // Not a capture: no 500 has been seen from login. Only its status
      // matters here.
      ..onPath(ApiEndpoints.authLogin, const FakeResponse(statusCode: 500));
    final router = await openSignUp(tester);

    await createAccount(tester);

    expect(routerLocation(router), startsWith(AppRoutes.signInPath));
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(SignUpPage), findsNothing);
    expect(
      find.textContaining(l10n.signInAccountCreatedBanner, findRichText: true),
      findsOneWidget,
    );
    final email = tester.widget<EditableText>(find.byType(EditableText).first);
    expect(email.controller.text, _email);
    verifyNever(() => api.secureStorage.writeToken(any()));
  });
}
