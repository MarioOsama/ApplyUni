import 'dart:async';
import 'dart:convert';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/change_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/password_reset_success_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fake_ticker.dart';
import 'auth_api_harness.dart';
import 'auth_app_harness.dart';
import 'auth_fixtures.dart';
import 'auth_samples.dart';

// The student of these flows. Distinctive values, so a match in a log line
// can only be a leak.
const String _typedEmail = '  NoPii.Student@Example.com ';
const String _email = 'nopii.student@example.com';
const String _firstName = 'Rehabqa';
const String _lastName = 'Elsharkawyqa';
const String _typedPhone = '10 1234 5678';
const String _phone = '+201012345678';
const String _localPhone = '01012345678';
const String _password = ' Uniq-Pa55word ';
// Spec 004: the codes and the new password. Digits no log line holds by
// chance (no timestamp or status code has them).
const String _code = '739146';
const String _wrongCode = '264819';
const String _newPassword = ' Uniq-N3w-Pa55 ';

/// Every line the app's logger wrote, as the console would show it.
class _Recorder extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);
}

/// What must never be in a log line (SC-008, FR-037), case-insensitive: the
/// email, the names, the phone number in every form, the password and the
/// token, whole or any of its three parts.
List<String> get _personalData => [
  _email,
  _firstName,
  _lastName,
  _phone,
  _localPhone,
  _typedPhone,
  // The national number, without the country code or the trunk 0.
  _phone.substring(3),
  _password.trim(),
  _code,
  _wrongCode,
  _newPassword.trim(),
  fixtureToken,
  for (final part in fixtureToken.split('.'))
    if (part.length >= 8) part.substring(0, 8),
];

/// Fails on a line holding any of [_personalData].
void _expectNoPersonalData(List<String> lines) {
  for (final line in lines) {
    final lower = line.toLowerCase();
    for (final value in _personalData) {
      expect(
        lower.contains(value.toLowerCase()),
        isFalse,
        reason: 'a log line holds "$value": $line',
      );
    }
  }
}

/// `auth/<name>.json` as captured, with this student's details in place of
/// the fixture's: same shape, same status.
FakeResponse _reply(String name) {
  Object? swap(Object? json) => switch (json) {
    final Map<String, Object?> map => {
      for (final MapEntry(:key, :value) in map.entries)
        key: switch (key) {
          'email' || 'userName' => _email,
          'firstName' => _firstName,
          'lastName' => _lastName,
          'phoneNumber' => _localPhone,
          _ => swap(value),
        },
    },
    final List<Object?> list => [for (final item in list) swap(item)],
    _ => json,
  };
  final fixture = authFixture(name);
  return FakeResponse.json(
    swap(fixture['body']),
    statusCode: fixture['status']! as int,
  );
}

/// The four auth flows that send or keep personal data, over the real
/// stack with request logging on, write no personal data to the log
/// (T072, SC-008, FR-037). The logger is the app's own `AppLogger`, so this
/// checks its redaction and every message the flows log. Spec 004 adds the
/// reset and the change, whose codes and passwords must not leak either
/// (T045, SC-008, FR-032).
void main() {
  final l10n = AppLocalizationsEn();
  final start = DateTime.utc(2026, 10, 29, 12);
  late AuthApiHarness api;
  late _Recorder recorder;
  late DateTime now;
  late FakeTicker ticker;

  setUp(() async {
    recorder = _Recorder();
    now = start;
    ticker = FakeTicker();
    // Registered first, so the auth stack uses them: the resend countdown
    // is moved by hand (auth_dependencies).
    sl
      ..registerLazySingleton<DateTime Function()>(
        () =>
            () => now,
      )
      ..registerLazySingleton<Ticker>(() => ticker);
    final logger = AppLogger(
      redactor: const Redactor(),
      // Every level, as in a debug build (the default under test).
      output: recorder,
    );
    api = AuthApiHarness(logger: logger);
    await registerAuthApp(api, logger: logger);
    // One real store behind both the API stack and the session code, so
    // the token the stack sends is the one the session saved.
    FlutterSecureStorage.setMockInitialValues({});
    final real = SecureStorageServiceImpl(
      storage: const FlutterSecureStorage(),
    );
    final storage = api.secureStorage;
    when(storage.readToken).thenAnswer((_) => real.readToken());
    when(() => storage.writeToken(any())).thenAnswer(
      (call) => real.writeToken(call.positionalArguments.single as String),
    );
    when(storage.readUserId).thenAnswer((_) => real.readUserId());
    when(() => storage.writeUserId(any())).thenAnswer(
      (call) => real.writeUserId(call.positionalArguments.single as String),
    );
    when(storage.readSessionDetails).thenAnswer(
      (_) => real.readSessionDetails(),
    );
    when(() => storage.writeSessionDetails(any())).thenAnswer(
      (call) =>
          real.writeSessionDetails(call.positionalArguments.single as String),
    );
    when(storage.readExpiredStudentMarker).thenAnswer(
      (_) => real.readExpiredStudentMarker(),
    );
    when(() => storage.writeExpiredStudentMarker(any())).thenAnswer(
      (call) => real.writeExpiredStudentMarker(
        call.positionalArguments.single as String,
      ),
    );
    when(storage.deleteExpiredStudentMarker).thenAnswer(
      (_) => real.deleteExpiredStudentMarker(),
    );
    when(storage.clear).thenAnswer((_) => real.clear());
    when(storage.clearAll).thenAnswer((_) => real.clearAll());
    await sl<PreferencesService>().markOnboardingSeen();
  });

  const student = Student(
    firstName: _firstName,
    lastName: _lastName,
    email: _email,
  );

  /// Boots signed in, with this student's session saved.
  Future<GoRouter> bootSignedIn(WidgetTester tester) async {
    await sl<AuthLocalDataSource>().saveSession(
      Session(
        token: fixtureToken,
        userId: sampleUserId,
        expiresAt: sampleExpiresAt,
        student: student,
      ),
    );
    return bootAuthApp(
      tester,
      initial: const AuthState.authenticated(student: student),
    );
  }

  Future<void> signIn(WidgetTester tester) async {
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), _typedEmail);
    await tester.enterText(fields.at(1), _password);
    final button = find.widgetWithText(AppButton, l10n.signInButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  /// The flow really logged its requests, so the check isn't vacuous.
  void expectLogged(List<String> paths) {
    final log = recorder.lines.join('\n');
    for (final path in paths) {
      expect(log, contains('--> POST https://api.example.com$path'));
    }
  }

  testWidgets('sign in', (tester) async {
    api.adapter.onPath(ApiEndpoints.authLogin, _reply('login_success_200'));
    final router = await bootAuthApp(tester);

    await signIn(tester);

    expect(routerLocation(router), AppRoutes.explorePath);
    expectLogged([ApiEndpoints.authLogin]);
    _expectNoPersonalData(recorder.lines);
  });

  testWidgets('a wrong password', (tester) async {
    api.adapter.onPath(
      ApiEndpoints.authLogin,
      _reply('login_wrong_password_400'),
    );
    final router = await bootAuthApp(tester);

    await signIn(tester);

    expect(routerLocation(router), AppRoutes.signInPath);
    expectLogged([ApiEndpoints.authLogin]);
    _expectNoPersonalData(recorder.lines);
  });

  testWidgets('create account', (tester) async {
    api.adapter
      ..onPath(ApiEndpoints.authCreate, _reply('create_success_200'))
      ..onPath(ApiEndpoints.authLogin, _reply('login_success_200'));
    final router = await bootAuthApp(tester);
    final link = find.text(l10n.signInCreateAccountLink);
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), _firstName);
    await tester.enterText(fields.at(1), _lastName);
    await tester.enterText(fields.at(2), _typedEmail);
    await tester.enterText(fields.at(3), _typedPhone);
    await tester.enterText(fields.at(4), _password);
    final button = find.widgetWithText(AppButton, l10n.signUpButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.byType(AccountCreatedPage), findsOneWidget);
    expect(routerLocation(router), AppRoutes.accountCreatedPath);
    // The request carried every detail, so the log had them to leak.
    final body =
        jsonDecode(utf8.decode(api.adapter.requestBodies.first))
            as Map<String, Object?>;
    expect(
      (body['firstName'], body['lastName'], body['phoneNumber']),
      (_firstName, _lastName, _phone),
    );
    expectLogged([ApiEndpoints.authCreate, ApiEndpoints.authLogin]);
    _expectNoPersonalData(recorder.lines);
  });

  testWidgets('sign out', (tester) async {
    api.adapter.onPath(
      ApiEndpoints.authLogout,
      authFakeResponse('logout_with_token_302'),
    );
    final router = await bootSignedIn(tester);
    router.go(AppTab.profile.path);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(isolate(l10n.profileSignOut)));
    await tester.tap(find.text(isolate(l10n.profileSignOut)));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, l10n.signOutConfirm));
    await tester.pumpAndSettle();

    expect(routerLocation(router), AppRoutes.signInPath);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    expectLogged([ApiEndpoints.authLogout]);
    _expectNoPersonalData(recorder.lines);
  });

  testWidgets('session expiry, then the student signs back in', (
    tester,
  ) async {
    api.adapter
      ..onPath(ApiEndpoints.universities, const FakeResponse(statusCode: 401))
      ..onPath(ApiEndpoints.authLogin, _reply('login_success_200'));
    final router = await bootSignedIn(tester);

    // Any request with the stored token that answers 401. Pumped while it
    // runs: the test's clock is fake, so an awaited request never ends.
    final request = expectLater(
      sl<ApiClient>().get<Object?>(
        ApiEndpoints.universities,
        parse: (json) => json,
      ),
      throwsA(isA<UnauthorizedException>()),
    );
    await tester.pumpAndSettle();
    await request;
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.textContaining(l10n.signInExpiredBannerTitle), findsOneWidget);

    await signIn(tester);

    expect(routerLocation(router), AppRoutes.explorePath);
    final log = recorder.lines.join('\n');
    expect(log, contains('ERROR badResponse 401 GET'));
    // The request sent the token, and the log shows it redacted.
    expect(log, contains('"Authorization":"[REDACTED]"'));
    expectLogged([ApiEndpoints.authLogin]);
    _expectNoPersonalData(recorder.lines);
  });

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder fieldsOf(Type page) => find.descendant(
    of: find.byType(page),
    matching: find.byType(EditableText),
  );

  testWidgets('password recovery, with a wrong code and a resend', (
    tester,
  ) async {
    api.adapter
      ..onPath(ApiEndpoints.authForgotPassword, _reply('forgot_success_200'))
      ..onPath(ApiEndpoints.authVerifyOtp, _reply('verify_invalid_code_400'))
      ..onPath(ApiEndpoints.authResetPassword, _reply('reset_success_200'))
      ..onPath(ApiEndpoints.authLogin, _reply('login_success_200'));
    final router = await bootAuthApp(tester);

    await tester.enterText(find.byType(EditableText).first, _typedEmail);
    await tapText(tester, l10n.signInForgotPassword);
    expect(find.byType(ForgotPasswordEmailPage), findsOneWidget);
    await tapText(tester, l10n.resetSendCode);
    expect(find.byType(VerifyOtpPage), findsOneWidget);

    await tester.enterText(fieldsOf(VerifyOtpPage), _wrongCode);
    await tester.pumpAndSettle();
    expect(find.byType(VerifyOtpPage), findsOneWidget);

    // The minute is over: "Resend code" sends a new one.
    now = start.add(const Duration(seconds: 61));
    unawaited(ticker.tick());
    await tester.pump(Duration.zero);
    await tester.pumpAndSettle();
    await tapText(tester, l10n.resetResendCode);

    api.adapter.onPath(
      ApiEndpoints.authVerifyOtp,
      _reply('verify_success_200'),
    );
    await tester.enterText(fieldsOf(VerifyOtpPage), _code);
    await tester.pumpAndSettle();
    expect(find.byType(ResetPasswordPage), findsOneWidget);
    final passwords = fieldsOf(ResetPasswordPage);
    await tester.enterText(passwords.at(0), _newPassword);
    await tester.enterText(passwords.at(1), _newPassword);
    await tapText(tester, l10n.resetSaveAndSignIn);
    expect(find.byType(PasswordResetSuccessPage), findsOneWidget);
    await tapText(tester, l10n.passwordUpdatedContinue);

    expect(routerLocation(router), AppRoutes.explorePath);
    // Two code requests: the first and the resend.
    expect(
      api.adapter.requests.where(
        (r) => r.path == ApiEndpoints.authForgotPassword,
      ),
      hasLength(2),
    );
    expectLogged([
      ApiEndpoints.authForgotPassword,
      ApiEndpoints.authVerifyOtp,
      ApiEndpoints.authResetPassword,
      ApiEndpoints.authLogin,
    ]);
    _expectNoPersonalData(recorder.lines);
  });

  testWidgets('change password, with a wrong current password', (
    tester,
  ) async {
    api.adapter.onPath(
      ApiEndpoints.authChangePassword,
      _reply('change_wrong_current_400'),
    );
    final router = await bootSignedIn(tester);
    router.go(AppTab.profile.path);
    await tester.pumpAndSettle();
    await tapText(tester, isolate(l10n.profileChangePassword));
    expect(find.byType(ChangePasswordPage), findsOneWidget);

    Future<void> change() async {
      final fields = fieldsOf(ChangePasswordPage);
      await tester.enterText(fields.at(0), _password);
      await tester.enterText(fields.at(1), _newPassword);
      await tester.enterText(fields.at(2), _newPassword);
      await tapText(tester, l10n.changePasswordButton);
    }

    await change();
    expect(find.text(l10n.errorCurrentPasswordWrong), findsOneWidget);

    api.adapter.onPath(
      ApiEndpoints.authChangePassword,
      _reply('change_success_200'),
    );
    await change();

    expect(find.byType(ProfilePage), findsOneWidget);
    expect(routerLocation(router), AppTab.profile.path);
    expectLogged([ApiEndpoints.authChangePassword]);
    _expectNoPersonalData(recorder.lines);
  });

  test('the check fails on a line with personal data', () {
    for (final value in [
      _email.toUpperCase(),
      _firstName,
      _phone,
      _code,
      _newPassword.trim(),
    ]) {
      expect(
        () => _expectNoPersonalData(['--> POST body: {"x": "$value"}']),
        throwsA(isA<TestFailure>()),
        reason: value,
      );
    }
    _expectNoPersonalData(['--> POST body: {"email": "[REDACTED]"}']);
  });
}
