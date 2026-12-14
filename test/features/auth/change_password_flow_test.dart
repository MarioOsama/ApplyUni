import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/change_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_ticker.dart';
import 'auth_api_harness.dart';
import 'auth_app_harness.dart';
import 'auth_fixtures.dart';
import 'auth_samples.dart';

const String _current = 'Old-pa55 word';
const String _password = 'New-pa55 word!';
const String _code = '481516';

/// Change password end to end (US4, T043): the real router, guard,
/// `AuthBloc`, pages, cubit, blocs, use cases, repository, API stack,
/// preferences and secure-storage service, over an in-memory key store and
/// the captured replies. The clock and the ticker are the test's.
void main() {
  final en = AppLocalizationsEn();
  final start = DateTime.utc(2026, 10, 29, 12);
  late AuthApiHarness api;
  late DateTime now;

  setUp(() async {
    api = AuthApiHarness();
    now = start;
    // Registered first, so the auth stack uses them (auth_dependencies).
    sl
      ..registerLazySingleton<DateTime Function()>(
        () =>
            () => now,
      )
      ..registerLazySingleton<Ticker>(FakeTicker.new);
    await registerAuthApp(api);
    FlutterSecureStorage.setMockInitialValues({});
    await sl.unregister<SecureStorageService>();
    sl.registerLazySingleton<SecureStorageService>(
      () => SecureStorageServiceImpl(storage: const FlutterSecureStorage()),
    );
    // The API stack's interceptors read the token from the harness's
    // storage; here it is the device's, so requests carry the real session
    // and a 401 is its expiry.
    when(
      api.secureStorage.readToken,
    ).thenAnswer((_) => sl<SecureStorageService>().readToken());
    // A signed-in student on a device that has been set up before.
    await sl<AuthLocalDataSource>().saveSession(sampleSession);
    final preferences = sl<PreferencesService>();
    await preferences.markOnboardingSeen();
    await preferences.markFirstLaunchDone();
  });

  AuthState authState(WidgetTester tester) =>
      tester.element(find.byType(Navigator).first).read<AuthBloc>().state;

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<GoRouter> openProfile(
    WidgetTester tester, {
    Student? student,
  }) async {
    final router = await bootAuthApp(
      tester,
      initial: AuthState.authenticated(
        student: student ?? sampleSession.student,
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(AppTab.profile.label(en)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
    return router;
  }

  Future<void> openChangePassword(WidgetTester tester) async {
    await tapText(tester, isolate(en.profileChangePassword));
    expect(find.byType(ChangePasswordPage), findsOneWidget);
  }

  Finder field(int index) => find
      .descendant(
        of: find.byType(AppPasswordField),
        matching: find.byType(TextField),
      )
      .at(index);

  Future<void> submitChange(WidgetTester tester) async {
    await tester.enterText(field(0), _current);
    await tester.enterText(field(1), _password);
    await tester.enterText(field(2), _password);
    await tapText(tester, en.changePasswordButton);
  }

  List<String> changeTokens() => [
    for (final request in api.adapter.requests)
      if (request.path == ApiEndpoints.authChangePassword)
        '${request.headers['Authorization']}',
  ];

  testWidgets('Profile → Change password → Profile with "Password '
      'updated", still signed in; the next request carries the same token '
      '(US4, research R5)', (tester) async {
    api.adapter.onPath(
      ApiEndpoints.authChangePassword,
      authFakeResponse('change_success_200'),
    );
    final router = await openProfile(tester);
    await openChangePassword(tester);

    await submitChange(tester);

    expect(routerLocation(router), AppRoutes.profilePath);
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text(en.passwordUpdatedSnackbar), findsOneWidget);
    expect(authState(tester).isSignedIn, isTrue);

    // The session stayed valid: a second change sends the same token.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await openChangePassword(tester);
    await submitChange(tester);
    expect(changeTokens(), [
      'Bearer ${sampleSession.token}',
      'Bearer ${sampleSession.token}',
    ]);
    expect(
      await sl<AuthPreferencesRepository>().readChangeAttempts(),
      ChangePasswordAttempts.none,
    );
  });

  testWidgets('five wrong current passwords: a 30 s wait, which a new '
      'screen (a restart) still shows, and sign-out clears (FR-024a)', (
    tester,
  ) async {
    api.adapter
      ..onPath(
        ApiEndpoints.authChangePassword,
        authFakeResponse('change_wrong_current_400'),
      )
      ..onPath(
        ApiEndpoints.authLogout,
        authFakeResponse('logout_with_token_302'),
      );
    await openProfile(tester);
    await openChangePassword(tester);

    for (var i = 0; i < ChangePasswordAttempts.maxFailures; i++) {
      // Each wrong one clears the current password; the rest stays.
      await submitChange(tester);
      expect(find.text(en.errorCurrentPasswordWrong), findsOneWidget);
      expect(authState(tester).isSignedIn, isTrue, reason: 'FR-021');
    }
    expect(changeTokens(), hasLength(ChangePasswordAttempts.maxFailures));
    expect(find.text(en.changePasswordWaitCountdown(30)), findsOneWidget);

    // Leave and come back: a new cubit reads the same preferences.
    now = now.add(const Duration(seconds: 10));
    await tester.tap(find.bySemanticsLabel(en.actionBack));
    await tester.pumpAndSettle();
    await openChangePassword(tester);
    expect(find.text(en.changePasswordWaitCountdown(20)), findsOneWidget);
    await tester.enterText(field(0), _current);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(changeTokens(), hasLength(ChangePasswordAttempts.maxFailures));

    // Sign-out clears the count with the session.
    await tester.tap(find.bySemanticsLabel(en.actionBack));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(isolate(en.profileSignOut)));
    await tapText(tester, isolate(en.profileSignOut));
    await tester.tap(find.widgetWithText(AppButton, en.signOutConfirm));
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(
      await sl<AuthPreferencesRepository>().readChangeAttempts(),
      ChangePasswordAttempts.none,
    );
  });

  testWidgets("a 401 runs spec 003's session-expired flow (FR-026)", (
    tester,
  ) async {
    api.adapter.onPath(
      ApiEndpoints.authChangePassword,
      authFakeResponse('change_no_token_401'),
    );
    final router = await openProfile(tester);
    await openChangePassword(tester);

    await submitChange(tester);

    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(ChangePasswordPage), findsNothing);
    // Sign in shows the expiry note (and AuthBloc drops it once shown).
    expect(
      find.textContaining(en.signInExpiredBannerBody, findRichText: true),
      findsOneWidget,
    );
    expect(authState(tester).isSignedIn, isFalse);
    expect(routerLocation(router), startsWith(AppRoutes.signInPath));
    // The session is gone; 003 keeps only its expired-student marker.
    expect(await sl<SecureStorageService>().readToken(), isNull);
  });

  group('own-account reset (FR-027)', () {
    setUp(() {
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
        ..onPath(
          ApiEndpoints.authChangePassword,
          authFakeResponse('change_success_200'),
        )
        ..onPath(
          ApiEndpoints.authLogout,
          authFakeResponse('logout_with_token_302'),
        );
    });

    /// Change password → "Forgot your current password?" → A.6 with the
    /// account email (or [typed], for an account without one) → A.7
    /// (paste) → A.8 → "Save and sign in".
    Future<void> resetOwnPassword(WidgetTester tester, {String? typed}) async {
      await openChangePassword(tester);
      await tapText(tester, en.changePasswordForgotCurrent);
      expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
      final emailField = find.descendant(
        of: find.byType(ForgotPasswordEmailPage),
        matching: find.byType(TextField),
      );
      final email = tester.widget<TextField>(emailField);
      if (typed == null) {
        expect(email.controller?.text, sampleStudent.email);
        expect(email.enabled, isFalse);
      } else {
        expect(email.controller?.text, isEmpty);
        expect(email.enabled, isTrue);
        await tester.enterText(emailField, typed);
      }
      await tapText(tester, en.resetSendCode);
      expect(find.byType(VerifyOtpPage), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(AppOtpField),
          matching: find.byType(TextField),
        ),
        _code,
      );
      await tester.pumpAndSettle();
      expect(find.byType(ResetPasswordPage), findsOneWidget);
      final fields = find.descendant(
        of: find.byType(ResetPasswordPage),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), _password);
      await tester.enterText(fields.at(1), _password);
      await tapText(tester, en.resetSaveAndSignIn);
    }

    testWidgets('success: Profile with the note, still signed in, and the '
        "next request carries the new token from the reset's sign-in", (
      tester,
    ) async {
      api.adapter.onPath(
        ApiEndpoints.authLogin,
        authFakeResponse('login_success_200'),
      );
      final router = await openProfile(tester);

      await resetOwnPassword(tester);

      expect(routerLocation(router), AppRoutes.profilePath);
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.text(en.passwordUpdatedSnackbar), findsOneWidget);
      expect(authState(tester).isSignedIn, isTrue);
      final token = await sl<SecureStorageService>().readToken();
      expect(token, isNotNull);
      expect(token, isNot(sampleSession.token));
      // Nothing personal travelled in a location (recovery-routing §4).
      expect(router.routerDelegate.currentConfiguration.extra, isNull);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await openChangePassword(tester);
      await submitChange(tester);
      expect(changeTokens(), ['Bearer $token']);
    });

    testWidgets('the sign-in after it fails: Sign in with the email and the '
        'note, no `from`, the device cleared, and logout sent with the old '
        'token (U1)', (tester) async {
      api.adapter.onPath(
        ApiEndpoints.authLogin,
        authFakeResponse('login_wrong_password_400'),
      );
      // A wrong current password earlier, cleared with the session.
      await sl<AuthPreferencesRepository>().recordChangeFailure(start);
      final router = await openProfile(tester);

      await resetOwnPassword(tester);

      expect(find.byType(SignInPage), findsOneWidget);
      expect(routerLocation(router), AppRoutes.signInPath);
      expect(
        find.textContaining(en.signInPasswordUpdatedBanner, findRichText: true),
        findsOneWidget,
      );
      final signInEmail = tester.widget<EditableText>(
        find
            .descendant(
              of: find.byType(SignInPage),
              matching: find.byType(EditableText),
            )
            .first,
      );
      expect(signInEmail.controller.text, sampleStudent.email);
      expect(authState(tester).isSignedIn, isFalse);
      expect(await const FlutterSecureStorage().readAll(), isEmpty);
      expect(
        await sl<AuthPreferencesRepository>().readChangeAttempts(),
        ChangePasswordAttempts.none,
      );
      final logout = api.adapter.requests.singleWhere(
        (r) => r.path == ApiEndpoints.authLogout,
      );
      expect(logout.headers['Authorization'], 'Bearer ${sampleSession.token}');
    });

    testWidgets('an account without an email: the student types one, and '
        'after the reset signs in again on Sign in, with that email and the '
        'note (Maro, 2026-10-29)', (tester) async {
      api.adapter.onPath(
        ApiEndpoints.authLogin,
        authFakeResponse('login_success_200'),
      );
      final router = await openProfile(tester, student: Student.empty);

      await resetOwnPassword(tester, typed: sampleStudent.email);

      expect(find.byType(SignInPage), findsOneWidget);
      expect(routerLocation(router), AppRoutes.signInPath);
      expect(
        find.textContaining(en.signInPasswordUpdatedBanner, findRichText: true),
        findsOneWidget,
      );
      final signInEmail = tester.widget<EditableText>(
        find
            .descendant(
              of: find.byType(SignInPage),
              matching: find.byType(EditableText),
            )
            .first,
      );
      expect(signInEmail.controller.text, sampleStudent.email);
      expect(authState(tester).isSignedIn, isFalse);
      // The reset's session isn't kept: logged out, and the device cleared.
      // Only the account's record of known sign-in methods stays (emptied by
      // the reset: spec 009 T043); sign-out keeps it by design.
      expect(
        (await const FlutterSecureStorage().readAll()).keys,
        everyElement('known_sign_in_methods'),
      );
      final logout = api.adapter.requests.singleWhere(
        (r) => r.path == ApiEndpoints.authLogout,
      );
      // Sent with the reset's new session, the one on the device then.
      expect(
        logout.headers['Authorization'],
        allOf(startsWith('Bearer '), isNot('Bearer ${sampleSession.token}')),
      );
      expect(router.routerDelegate.currentConfiguration.extra, isNull);
    });
  });
}
