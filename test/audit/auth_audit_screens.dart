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
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/auth/auth_samples.dart';
import '../features/auth/recovery_test_setup.dart';
import '../features/auth/sign_in_test_setup.dart';
import '../features/auth/sign_up_test_setup.dart';
import '../helpers/pump_app.dart';
import 'audit_screens.dart';

/// Registers the Sign in and Create account cubits and the reset flow's
/// bloc that their routes read.
void registerAuthAuditServices() {
  registerFakeSignIn(sl);
  registerFakeSignUp(sl);
  registerFakeRecovery(sl);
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

/// Every auth screen and both sheets: A.1–A.5 and A.10–A.14, the Forgot
/// password placeholder and the three guest prompts.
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
