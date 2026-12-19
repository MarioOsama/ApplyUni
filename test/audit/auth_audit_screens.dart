/// The auth screens and sheets (spec 003, T071), as `AuditScreen`s for 002's
/// audits: the small-screen sweep, the tap-target audit, and spec 003's own
/// `auth_screens_audit_test.dart`.
///
/// Each opens through the real routes, outside the guard, under the session
/// it needs. Call [registerAuthAuditServices] from `setUp`, after
/// `registerAuditServices`.
library;

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/change_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/password_reset_success_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/auth/auth_samples.dart';
import '../features/auth/change_password_test_setup.dart';
import '../features/auth/recovery_test_setup.dart';
import '../features/auth/sign_in_test_setup.dart';
import '../features/auth/sign_up_test_setup.dart';
import '../helpers/pump_app.dart';
import 'audit_screens.dart';

/// Registers the Sign in, Create account and Change password cubits and
/// the reset flow's bloc that their routes read.
///
/// The reset flow runs on mocked use cases that send a code, accept it and
/// reset the password, so an entry for a later step drives the flow to it:
/// the step guard sends a direct link back to step 1 (spec 004, T044).
void registerAuthAuditServices() {
  registerFakeSignIn(sl);
  registerFakeSignUp(sl);
  registerFakeRecovery(sl);
  registerFakeChangePassword(sl);
}

const AuthState _signedOut = AuthState.unauthenticated();
const AuthState _signedIn = AuthState.authenticated(student: sampleStudent);

/// Opens [location] (after [below], pushed over it when given) under
/// [session], then runs [then] on the open screen.
AuditScreen _route(
  String name,
  String location, {
  AuthState session = _signedOut,
  String? below,
  Future<void> Function(WidgetTester tester, AppLocalizations l10n)? then,
}) => AuditScreen(name, (tester, layout) async {
  // One router per test: rootNavigatorKey is a static GlobalKey.
  final router = AppRouter.create(
    flavor: Flavor.prod,
    errorReporter: const NoopErrorReporter(),
  );
  addTearDown(router.dispose);
  await tester.pumpRouterApp(
    router,
    size: layout.size,
    textScale: layout.textScale,
    locale: layout.locale,
    authState: session,
  );
  if (below != null) {
    router.go(below);
    await tester.pumpAndSettle();
    // Not awaited: it completes when the pushed screen pops.
    // ignore: unawaited_futures
    router.push(location);
  } else {
    router.go(location);
  }
  await tester.pumpAndSettle();
  await then?.call(tester, lookupAppLocalizations(layout.locale));
});

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _fieldsOf(Type page) =>
    find.descendant(of: find.byType(page), matching: find.byType(EditableText));

/// A.6 → A.7: an email, when the field is empty, then "Send code".
Future<void> _toCode(WidgetTester tester, AppLocalizations l10n) async {
  final email = _fieldsOf(ForgotPasswordEmailPage);
  if (tester.widget<EditableText>(email).controller.text.isEmpty) {
    await tester.enterText(email, sampleStudent.email);
    await tester.pumpAndSettle();
  }
  await _tap(tester, find.text(l10n.resetSendCode));
  expect(find.byType(VerifyOtpPage), findsOneWidget);
}

/// A.6 → A.7 → A.8: the code, typed in full, is checked at once.
Future<void> _toNewPassword(WidgetTester tester, AppLocalizations l10n) async {
  await _toCode(tester, l10n);
  await tester.enterText(_fieldsOf(VerifyOtpPage), '481516');
  await tester.pumpAndSettle();
  expect(find.byType(ResetPasswordPage), findsOneWidget);
}

/// A.6 → A.7 → A.8 → A.9.
Future<void> _toDone(WidgetTester tester, AppLocalizations l10n) async {
  await _toNewPassword(tester, l10n);
  final fields = _fieldsOf(ResetPasswordPage);
  await tester.enterText(fields.at(0), 'New-pa55 word!');
  await tester.enterText(fields.at(1), 'New-pa55 word!');
  await _tap(tester, find.text(l10n.resetSaveAndSignIn));
  expect(find.byType(PasswordResetSuccessPage), findsOneWidget);
}

/// Every auth screen and both sheets: A.1–A.5 and A.10–A.14, the three
/// guest prompts, and spec 004's A.6–A.9 and A.15, with A.6–A.8 also for
/// the signed-in student's own account.
final List<AuditScreen> authScreens = [
  _route('A.1 Welcome', AppRoutes.welcomePath),
  _route('A.2 How it works', AppRoutes.howItWorksPath),
  _route(
    'A.3 Create account (3 / 3)',
    '${AppRoutes.signUpPath}?${AppRoutes.stepQuery}=3',
    below: AppRoutes.howItWorksPath,
  ),
  _route('A.3 Create account (first screen)', AppRoutes.signUpPath),
  _route(
    'A.14 password rules',
    AppRoutes.signUpPath,
    then: (tester, _) async {
      final field = find.descendant(
        of: find.byType(AppPasswordField),
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(field);
      await tester.enterText(field, 'abc');
      await tester.pumpAndSettle();
      expect(find.byType(AppChecklist), findsOneWidget);
    },
  ),
  _route(
    'A.13 country code sheet',
    AppRoutes.signUpPath,
    then: (tester, l10n) async {
      // The code box, by the code it shows: semantics may be off here.
      await _tap(
        tester,
        find.descendant(
          of: find.byType(AppPhoneField),
          matching: find.textContaining('+20'),
        ),
      );
      expect(find.byType(AppCountryCodeSheet<String>), findsOneWidget);
    },
  ),
  _route(
    'A.4 Account created',
    AppRoutes.accountCreatedPath,
    session: const AuthState.authenticated(
      student: sampleStudent,
      isNewAccount: true,
    ),
  ),
  _route('A.5 Sign in (first screen)', AppRoutes.signInPath),
  _route(
    'A.5 Sign in (pushed)',
    AppRoutes.signInPath,
    below: AppRoutes.welcomePath,
  ),
  _route(
    'A.10 Sign in, session expired',
    '${AppRoutes.signInPath}?${AppRoutes.reasonQuery}='
        '${AppRoutes.reasonExpired}',
    session: const AuthState.unauthenticated(reason: UnauthReason.expired),
  ),
  _route(
    'A.5 Sign in, account created banner',
    AppRoutes.signInPath,
    session: const AuthState.unauthenticated(
      reason: UnauthReason.accountCreated,
      prefillEmail: 'student+003@example.com',
    ),
  ),
  _route('A.6 Reset email', AppRoutes.forgotPasswordPath),
  _route('A.7 Reset code', AppRoutes.forgotPasswordPath, then: _toCode),
  _route(
    'A.8 New password',
    AppRoutes.forgotPasswordPath,
    then: _toNewPassword,
  ),
  _route('A.9 Password updated', AppRoutes.forgotPasswordPath, then: _toDone),
  _route(
    'A.15 Change password',
    AppRoutes.changePasswordPath,
    session: _signedIn,
    below: AppTab.profile.path,
  ),
  _route(
    'A.15 Change password, every field message',
    AppRoutes.changePasswordPath,
    session: _signedIn,
    below: AppTab.profile.path,
    then: (tester, l10n) async {
      await _tap(tester, find.text(l10n.changePasswordButton));
      expect(find.byType(ChangePasswordPage), findsOneWidget);
    },
  ),
  _route(
    'A.6 Reset email, own account',
    AppRoutes.changePasswordResetPath,
    session: _signedIn,
    below: AppRoutes.changePasswordPath,
  ),
  _route(
    'A.7 Reset code, own account',
    AppRoutes.changePasswordResetPath,
    session: _signedIn,
    below: AppRoutes.changePasswordPath,
    then: _toCode,
  ),
  _route(
    'A.8 New password, own account',
    AppRoutes.changePasswordResetPath,
    session: _signedIn,
    below: AppRoutes.changePasswordPath,
    then: _toNewPassword,
  ),
  _route('A.11 Profile sign-out', AppTab.profile.path, session: _signedIn),
  _route(
    'A.12 sign-out sheet',
    AppTab.profile.path,
    session: _signedIn,
    then: (tester, l10n) async {
      await _tap(tester, find.text(isolate(l10n.profileSignOut)));
      expect(find.text(l10n.signOutConfirm), findsOneWidget);
    },
  ),
  for (final tab in [AppTab.saved, AppTab.applications, AppTab.profile])
    _route(
      'guest prompt: ${tab.name}',
      tab.path,
      session: const AuthState.guest(),
    ),
];
