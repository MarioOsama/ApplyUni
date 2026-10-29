import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/session_at_launch.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/password_reset_success_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_api_harness.dart';
import 'auth_app_harness.dart';
import 'auth_fixtures.dart';

const String _email = 'student@example.com';
const String _code = '481516';
const String _password = 'Pa55 word!';

/// Password recovery end to end (US3, T035): the real router, guard,
/// `AuthBloc`, pages, blocs, use cases, repository, API stack,
/// preferences and secure-storage service, over an in-memory key store and
/// the captured replies.
void main() {
  final en = AppLocalizationsEn();
  late AuthApiHarness api;

  setUp(() async {
    api = AuthApiHarness();
    await registerAuthApp(api);
    // The real service, so what the flow leaves behind can be read back
    // (SC-007).
    FlutterSecureStorage.setMockInitialValues({});
    await sl.unregister<SecureStorageService>();
    sl.registerLazySingleton<SecureStorageService>(
      () => SecureStorageServiceImpl(storage: const FlutterSecureStorage()),
    );
    final preferences = sl<PreferencesService>();
    await preferences.markOnboardingSeen();
    await preferences.markFirstLaunchDone();
    api.adapter
      ..onPath(
        ApiEndpoints.authForgotPassword,
        authFakeResponse('forgot_success_200'),
      )
      ..onPath(
        ApiEndpoints.authVerifyOtp,
        authFakeResponse('verify_success_200'),
      )
      ..onPath(
        ApiEndpoints.authResetPassword,
        authFakeResponse('reset_success_200'),
      )
      ..onPath(ApiEndpoints.authLogin, authFakeResponse('login_success_200'));
  });

  AuthState authState(WidgetTester tester) =>
      tester.element(find.byType(Navigator).first).read<AuthBloc>().state;

  /// Boots the app the way bootstrap does: from what a launch finds.
  Future<GoRouter> launch(WidgetTester tester) async {
    final found = (await sl<RestoreSessionUseCase>()(
      const NoParams(),
    )).getOrElse((_) => fail('no launch'));
    return bootAuthApp(tester, initial: SessionAtLaunch.from(found).authState);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder signInField(int index) => find
      .descendant(
        of: find.byType(SignInPage),
        matching: find.byType(EditableText),
      )
      .at(index);

  /// Five wrong passwords on Sign in, which start its 30 s wait. Each one
  /// clears the password (FR-013), so it is typed again.
  Future<void> failSignInFiveTimes(WidgetTester tester) async {
    await tester.enterText(signInField(0), _email);
    for (var i = 0; i < 5; i++) {
      await tester.enterText(signInField(1), 'wrong-pass');
      await tapText(tester, en.signInButton);
    }
    expect(
      await sl<PreferencesService>().readSignInWaitUntil(),
      isNotNull,
      reason: 'the wait started',
    );
  }

  /// A guest's way to Sign in: the Saved tab's prompt, which remembers it.
  Future<void> openSignInFromSaved(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(AppTab.saved.label(en)),
      ),
    );
    await tester.pumpAndSettle();
    await tapText(tester, en.guestPromptSignIn);
    expect(find.byType(SignInPage), findsOneWidget);
  }

  /// From Sign in, with the email typed: "Forgot password?" → A.6, filled
  /// in → "Send code" → A.7.
  Future<void> requestCode(WidgetTester tester) async {
    await tester.enterText(signInField(0), _email);
    await tapText(tester, en.signInForgotPassword);
    expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
    final email = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(ForgotPasswordEmailPage),
        matching: find.byType(EditableText),
      ),
    );
    expect(email.controller.text, _email);
    await tapText(tester, en.resetSendCode);
    expect(find.byType(VerifyOtpPage), findsOneWidget);
  }

  /// On A.7: the code pasted → A.8.
  Future<void> enterCode(WidgetTester tester) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(AppOtpField),
        matching: find.byType(TextField),
      ),
      _code,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ResetPasswordPage), findsOneWidget);
  }

  /// On A.8: the new password twice, then "Save and sign in".
  Future<void> savePassword(WidgetTester tester) async {
    final fields = find.descendant(
      of: find.byType(AppPasswordField),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), _password);
    await tester.enterText(fields.at(1), _password);
    await tapText(tester, en.resetSaveAndSignIn);
  }

  Future<void> resetPassword(WidgetTester tester) async {
    await requestCode(tester);
    await enterCode(tester);
    await savePassword(tester);
  }

  /// Every value the device keeps, prefs and secure storage.
  Future<List<String>> storedValues() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final secure = await const FlutterSecureStorage().readAll();
    return [
      for (final key in prefs.getKeys()) '$key=${prefs.get(key)}',
      for (final entry in secure.entries) '${entry.key}=${entry.value}',
    ];
  }

  /// SC-007: nothing kept holds the code, nor (unless [session]) the email.
  Future<void> expectNothingKept({bool session = false}) async {
    final values = await storedValues();
    for (final value in values) {
      expect(value, isNot(contains(_code)));
      expect(value, isNot(contains(_password)));
      if (!session) {
        expect(value.toLowerCase(), isNot(contains(_email)), reason: value);
      }
    }
  }

  Future<void> expectSignedIn(
    WidgetTester tester,
    GoRouter router,
    String at,
  ) async {
    expect(find.byType(PasswordResetSuccessPage), findsOneWidget);
    await tapText(tester, en.passwordUpdatedContinue);
    expect(routerLocation(router), at);
    expect(authState(tester).isSignedIn, isTrue);
    expect(router.canPop(), isFalse);
    expect(await sl<PreferencesService>().isGuestMode(), isFalse);
    await expectNothingKept(session: true);
  }

  testWidgets('signed out: Sign in → Forgot → A.6 filled in → A.7 (paste) → '
      'A.8 → A.9 → Continue → Explore', (tester) async {
    final router = await launch(tester);
    expect(find.byType(SignInPage), findsOneWidget);

    await resetPassword(tester);

    await expectSignedIn(tester, router, AppRoutes.explorePath);
    expect(
      api.adapter.requests.map((r) => r.path),
      [
        ApiEndpoints.authForgotPassword,
        ApiEndpoints.authVerifyOtp,
        ApiEndpoints.authResetPassword,
        ApiEndpoints.authLogin,
      ],
    );
  });

  testWidgets('signed out, on a Sign in that remembers Saved: Continue '
      'opens Saved', (tester) async {
    final router = await launch(tester);
    // A link, or a session that expired there, remembers the screen.
    router.go(AppRoutes.withFrom(AppRoutes.signInPath, AppRoutes.savedPath));
    await tester.pumpAndSettle();
    expect(routerLocation(router), '/sign-in?from=%2Fsaved');

    await resetPassword(tester);

    await expectSignedIn(tester, router, AppRoutes.savedPath);
  });

  testWidgets('as a guest: the same, ending signed in on the remembered '
      'screen with guest mode off', (tester) async {
    await sl<PreferencesService>().setGuestMode(value: true);
    final router = await launch(tester);
    expect(authState(tester), const AuthState.guest());
    await openSignInFromSaved(tester);

    await resetPassword(tester);

    await expectSignedIn(tester, router, AppRoutes.savedPath);
  });

  testWidgets('after five wrong passwords, the reset clears the sign-in '
      'wait (FR-017)', (tester) async {
    final router = await launch(tester);
    api.adapter.onPath(
      ApiEndpoints.authLogin,
      authFakeResponse('login_wrong_password_400'),
    );
    await failSignInFiveTimes(tester);
    final preferences = sl<PreferencesService>();

    api.adapter.onPath(
      ApiEndpoints.authLogin,
      authFakeResponse('login_success_200'),
    );
    await resetPassword(tester);

    expect(await preferences.readSignInWaitUntil(), isNull);
    expect(await preferences.readSignInFailures(), 0);
    await expectSignedIn(tester, router, AppRoutes.explorePath);
  });

  for (final guest in [false, true]) {
    testWidgets('${guest ? 'as a guest' : 'signed out'}: reset, but the '
        'sign-in after it fails → Sign in, with the email and the note '
        '(FR-019)', (tester) async {
      await sl<PreferencesService>().setGuestMode(value: guest);
      final router = await launch(tester);
      if (guest) await openSignInFromSaved(tester);
      // Five wrong passwords first: the wait is gone too (FR-017).
      api.adapter.onPath(
        ApiEndpoints.authLogin,
        authFakeResponse('login_wrong_password_400'),
      );
      await failSignInFiveTimes(tester);

      await resetPassword(tester);

      expect(find.byType(SignInPage), findsOneWidget);
      expect(find.byType(ResetPasswordPage), findsNothing);
      expect(
        routerLocation(router),
        guest ? '/sign-in?from=%2Fsaved' : AppRoutes.signInPath,
      );
      expect(
        find.textContaining(en.signInPasswordUpdatedBanner, findRichText: true),
        findsOneWidget,
      );
      expect(
        tester.widget<EditableText>(signInField(0)).controller.text,
        _email,
      );
      // No countdown: the button can be pressed again.
      final signInButton = find.widgetWithText(AppButton, en.signInButton);
      expect(signInButton, findsOneWidget);
      expect(tester.widget<AppButton>(signInButton).onPressed, isNotNull);
      expect(authState(tester).isSignedIn, isFalse);
      expect(await sl<PreferencesService>().isGuestMode(), isFalse);
      await expectNothingKept();
    });
  }

  // SC-007: leaving at A.6, A.7 or A.8 keeps nothing.
  for (final (name, steps) in [('A.6', 1), ('A.7', 2), ('A.8', 3)]) {
    testWidgets('leaving at $name keeps no email or code (SC-007)', (
      tester,
    ) async {
      await launch(tester);
      await tester.enterText(signInField(0), _email);
      await tapText(tester, en.signInForgotPassword);
      if (steps >= 2) await tapText(tester, en.resetSendCode);
      if (steps >= 3) await enterCode(tester);

      for (var i = 0; i < steps; i++) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }

      expect(find.byType(SignInPage), findsOneWidget);
      expect(find.byType(ForgotPasswordEmailPage), findsNothing);
      await expectNothingKept();
    });
  }
}
