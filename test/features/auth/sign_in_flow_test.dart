import 'dart:convert';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'auth_api_harness.dart';
import 'auth_app_harness.dart';
import 'auth_fixtures.dart';

/// Sign in end to end (US2, T038): the real router, guard, `AuthBloc`,
/// cubit, use cases, repository and API stack. Only the server (a scripted
/// adapter serving captured fixtures) and the device storage are fake.
void main() {
  late AuthApiHarness api;

  setUp(() async {
    api = AuthApiHarness();
    await registerAuthApp(api);
  });

  /// Types the credentials and taps "Sign in".
  Future<void> signIn(WidgetTester tester) async {
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '  Student@Example.com ');
    await tester.enterText(fields.at(1), ' secret-pass ');
    final button = find.widgetWithText(AppButton, 'Sign in');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('signs in, opens Explore and saves the session', (
    tester,
  ) async {
    api.adapter.onPath(
      ApiEndpoints.authLogin,
      authFakeResponse('login_success_200'),
    );
    final router = await bootAuthApp(tester);
    expect(routerLocation(router), AppRoutes.signInPath);

    await signIn(tester);

    expect(routerLocation(router), AppRoutes.explorePath);
    expect(find.byType(SignInPage), findsNothing);

    // One request, with the email trimmed and lower-cased and the password
    // as typed.
    expect(api.adapter.requests, hasLength(1));
    final body =
        jsonDecode(utf8.decode(api.adapter.requestBodies.single))
            as Map<String, Object?>;
    expect(body['email'], 'student@example.com');
    expect(body['password'], ' secret-pass ');

    // The session from the response is in secure storage.
    final token = switch (authFixture('login_success_200')) {
      {'body': {'data': {'token': final String token}}} => token,
      _ => fail('login_success_200 has no token'),
    };
    verify(() => api.secureStorage.writeToken(token));
    verify(() => api.secureStorage.writeUserId(any()));

    // Sign in was replaced, not stacked: back has nowhere to go.
    expect(router.canPop(), isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(routerLocation(router), AppRoutes.explorePath);
    expect(find.byType(SignInPage), findsNothing);
  });

  testWidgets('a wrong password stays on Sign in with the message', (
    tester,
  ) async {
    api.adapter.onPath(
      ApiEndpoints.authLogin,
      authFakeResponse('login_wrong_password_400'),
    );
    final router = await bootAuthApp(tester);

    await signIn(tester);

    expect(routerLocation(router), AppRoutes.signInPath);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    expect(api.adapter.requests, hasLength(1));
    verifyNever(() => api.secureStorage.writeToken(any()));
  });
}
