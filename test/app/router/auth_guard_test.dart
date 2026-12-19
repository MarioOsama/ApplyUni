import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_samples.dart';

/// One row of the guard table.
class _Row {
  const _Row(
    this.rule,
    this.state,
    this.location,
    this.expected, {
    this.dev,
    this.onboardingSeen = true,
  });

  final String rule;
  final AuthState state;
  final String location;
  final String? expected;
  final bool? dev;

  /// Whether Welcome was seen; only rule 9 reads it.
  final bool onboardingSeen;
}

const _signedOut = AuthState.unauthenticated();
const _expired = AuthState.unauthenticated(reason: UnauthReason.expired);
const _deleted = AuthState.unauthenticated(
  reason: UnauthReason.accountDeleted,
);
const _signedIn = AuthState.authenticated(student: sampleStudent);
const _guest = AuthState.guest();
const _newAccount = AuthState.authenticated(
  student: sampleStudent,
  isNewAccount: true,
);
const _otherStudent = AuthState.authenticated(
  student: sampleStudent,
  returnAllowed: false,
);

// The routes a fake router knows.
const _known = {
  '/',
  '/explore',
  '/saved',
  '/applications',
  '/profile',
  '/applications/42',
  '/sign-in',
  '/sign-up',
  '/account-created',
  '/profile/change-password',
  '/profile/change-password/reset',
  '/profile/change-password/reset/code',
  '/profile/change-password/reset/new-password',
  // No `/dev`: the prod table has none, and rule 1 lets the dev flavor's
  // through before any lookup.
};

const _changeFrom = '/sign-in?from=%2Fprofile%2Fchange-password';

bool _matches(String path) => _known.contains(Uri.parse(path).path);

/// A route table for a hand-built [GoRouterState], outside any router.
RouteConfiguration _emptyConfiguration() {
  final routing = ValueNotifier(
    RoutingConfig(
      routes: [GoRoute(path: '/sign-in', builder: (_, _) => const SizedBox())],
    ),
  );
  addTearDown(routing.dispose);
  return RouteConfiguration(
    routing,
    navigatorKey: GlobalKey<NavigatorState>(),
  );
}

void main() {
  const rows = [
    // Rule 1: dev routes pass in the dev flavor, whatever the session.
    _Row('1', _signedOut, '/dev', null, dev: true),
    _Row('1', _signedOut, '/dev/gallery', null, dev: true),
    _Row('1', _signedOut, '/explore/dev-sub', null, dev: true),
    _Row('1', _newAccount, '/dev/flow', null, dev: true),
    // …but not in prod, where they are unknown, account-only paths.
    // (an unknown path: no return location, rule 11)
    _Row('1 prod', _signedOut, '/dev', '/sign-in', dev: false),
    _Row('1 prod', _signedIn, '/dev', null, dev: false),

    // Rule 2: a new account stays on Account created.
    _Row('2', _newAccount, '/account-created', null),
    _Row('2', _newAccount, '/account-created?from=%2Fsaved', null),
    _Row('2', _newAccount, '/explore', '/account-created?from=%2Fexplore'),
    _Row(
      '2',
      _newAccount,
      '/sign-up?from=%2Fsaved',
      '/account-created?from=%2Fsaved',
    ),
    _Row(
      '2',
      _newAccount,
      '/sign-up?step=3&from=%2Fapplications%2F42',
      '/account-created?from=%2Fapplications%2F42',
    ),
    _Row('2', _newAccount, '/sign-up', '/account-created'),
    _Row('2', _newAccount, '/sign-in?from=%2Fsign-up', '/account-created'),
    _Row(
      '2',
      _newAccount,
      '/sign-up?from=https%3A%2F%2Fevil.example',
      '/account-created',
    ),
    _Row('2', _newAccount, '/nowhere', '/account-created'),

    // Rule 3: signed in, an auth route or Account created leads on.
    _Row('3', _signedIn, '/sign-in', '/explore'),
    _Row('3', _signedIn, '/sign-up', '/explore'),
    _Row('3', _signedIn, '/welcome', '/explore'),
    _Row('3', _signedIn, '/welcome/how-it-works', '/explore'),
    _Row('3', _signedIn, '/forgot-password', '/explore'),
    _Row('3', _signedIn, '/sign-in?from=%2Fsaved', '/saved'),
    _Row('3', _signedIn, '/account-created?from=%2Fsaved', '/saved'),
    _Row('3', _signedIn, '/account-created', '/explore'),
    _Row(
      '3',
      _signedIn,
      '/sign-in?from=%2Fapplications%2F42',
      '/applications/42',
    ),
    _Row('3 no route', _signedIn, '/sign-in?from=%2Fnowhere', '/explore'),
    _Row(
      '3 external',
      _signedIn,
      '/sign-in?from=https%3A%2F%2Fevil.example',
      '/explore',
    ),
    _Row('3 auth from', _signedIn, '/sign-in?from=%2Fsign-up', '/explore'),
    _Row(
      '3 loop',
      _signedIn,
      '/sign-in?from=%2Faccount-created',
      '/explore',
    ),
    _Row(
      '3 not allowed',
      _otherStudent,
      '/sign-in?from=%2Fsaved',
      '/explore',
    ),

    // Rule 4: signed in, everything else stays.
    _Row('4', _signedIn, '/explore', null),
    _Row('4', _signedIn, '/applications/42', null),
    _Row('4', _signedIn, '/', null),
    _Row('4', _signedIn, '/nowhere', null),

    // Rule 7: signed out, public routes stay.
    _Row('7', _signedOut, '/sign-in', null),
    _Row('7', _signedOut, '/sign-in?reason=expired', null),
    _Row('7', _signedOut, '/sign-up?step=3', null),
    _Row('7', _signedOut, '/welcome', null),
    _Row('7', _signedOut, '/welcome/how-it-works', null),
    _Row('7', _signedOut, '/forgot-password', null),
    _Row(
      '7',
      AuthState.unauthenticated(
        reason: UnauthReason.accountCreated,
        prefillEmail: 'student+003@example.com',
      ),
      '/sign-in',
      null,
    ),

    // Rule 8: expired, anywhere but a public route → Sign in with the
    // expired message and the return location.
    _Row('8', _expired, '/', '/sign-in?reason=expired&from=%2F'),
    _Row('8', _expired, '/explore', '/sign-in?reason=expired&from=%2Fexplore'),
    _Row(
      '8',
      _expired,
      '/applications/42',
      '/sign-in?reason=expired&from=%2Fapplications%2F42',
    ),
    _Row('8 no route', _expired, '/nowhere', '/sign-in?reason=expired'),
    // Before rule 1: an expiry on a dev route ends there too (T054). The
    // fake table has no dev paths, so no return location here; the real dev
    // router keeps it (session_expiry_test.dart).
    _Row('8 dev', _expired, '/dev', '/sign-in?reason=expired', dev: true),
    _Row(
      '8 dev',
      _expired,
      '/explore/dev-sub',
      '/sign-in?reason=expired',
      dev: true,
    ),
    _Row('8 public', _expired, '/sign-in?reason=expired', null),
    _Row('8 public', _expired, '/sign-up', null),

    // Rule 9: signed out before Welcome was seen, the plain launch (and any
    // tab root) → Welcome (FR-031).
    _Row('9', _signedOut, '/', '/welcome', onboardingSeen: false),
    _Row('9', _signedOut, '/explore', '/welcome', onboardingSeen: false),
    _Row('9', _signedOut, '/profile', '/welcome', onboardingSeen: false),
    // The onboarding screens themselves, and Sign in, stay (rule 7).
    _Row('9 public', _signedOut, '/welcome', null, onboardingSeen: false),
    _Row(
      '9 public',
      _signedOut,
      '/welcome/how-it-works',
      null,
      onboardingSeen: false,
    ),
    _Row('9 public', _signedOut, '/sign-in', null, onboardingSeen: false),
    _Row(
      '9 public',
      _signedOut,
      '/sign-up?step=3',
      null,
      onboardingSeen: false,
    ),
    // An expiry wins (rule 8), and an account-only link opens Sign in with
    // its return location (rule 11, FR-027 over FR-031).
    _Row(
      '9 expired',
      _expired,
      '/',
      '/sign-in?reason=expired&from=%2F',
      onboardingSeen: false,
    ),
    _Row(
      '9 link',
      _signedOut,
      '/applications/42',
      '/sign-in?from=%2Fapplications%2F42',
      onboardingSeen: false,
    ),
    // Only a signed-out student sees Welcome.
    _Row('9 guest', _guest, '/', null, onboardingSeen: false),
    _Row('9 signed in', _signedIn, '/', null, onboardingSeen: false),
    _Row(
      '9 signed in',
      _signedIn,
      '/welcome',
      '/explore',
      onboardingSeen: false,
    ),
    _Row(
      '9 new account',
      _newAccount,
      '/',
      '/account-created?from=%2F',
      onboardingSeen: false,
    ),

    // Rule 12: a deleted account lands on Welcome, seen or not, from any
    // route that isn't public (spec 009); the public ones stay.
    _Row('12', _deleted, '/', '/welcome'),
    _Row('12', _deleted, '/explore', '/welcome'),
    _Row('12', _deleted, '/profile', '/welcome'),
    _Row('12', _deleted, '/profile/change-password', '/welcome'),
    _Row('12', _deleted, '/applications/42', '/welcome'),
    _Row('12 unseen', _deleted, '/profile', '/welcome', onboardingSeen: false),
    _Row('12 dev', _deleted, '/dev', null, dev: true),
    _Row('12 public', _deleted, '/welcome', null),
    _Row('12 public', _deleted, '/welcome/how-it-works', null),
    _Row('12 public', _deleted, '/sign-in', null),
    _Row('12 public', _deleted, '/sign-up', null),

    // Rule 10: signed out, guest-allowed routes → Sign in.
    _Row('10', _signedOut, '/', '/sign-in'),
    _Row('10', _signedOut, '/explore', '/sign-in'),
    _Row('10', _signedOut, '/saved', '/sign-in'),
    _Row('10', _signedOut, '/profile', '/sign-in'),

    // Rule 11: signed out, account-only → Sign in with the return location.
    _Row(
      '11',
      _signedOut,
      '/applications/42',
      '/sign-in?from=%2Fapplications%2F42',
    ),
    _Row(
      '11 query',
      _signedOut,
      '/applications/42?tab=documents',
      '/sign-in?from=%2Fapplications%2F42%3Ftab%3Ddocuments',
    ),
    _Row('11 Account created', _signedOut, '/account-created', '/sign-in'),
    _Row('11 no route', _signedOut, '/nowhere', '/sign-in'),

    // Rule 5: a guest stays on guest-allowed routes, and may open the
    // public ones (a prompt, a link).
    _Row('5', _guest, '/', null),
    _Row('5', _guest, '/explore', null),
    _Row('5', _guest, '/saved', null),
    _Row('5', _guest, '/applications', null),
    _Row('5', _guest, '/profile', null),
    _Row('5 public', _guest, '/sign-in', null),
    _Row('5 public', _guest, '/sign-in?from=%2Fsaved', null),
    _Row('5 public', _guest, '/sign-up?from=%2Fsaved', null),
    _Row('5 public', _guest, '/welcome', null),
    _Row('5 public', _guest, '/forgot-password', null),

    // Rule 6: a guest, account-only → Sign in with the return location
    // (US4 #5).
    _Row('6', _guest, '/applications/42', '/sign-in?from=%2Fapplications%2F42'),
    _Row(
      '6 query',
      _guest,
      '/applications/42?tab=documents',
      '/sign-in?from=%2Fapplications%2F42%3Ftab%3Ddocuments',
    ),
    _Row('6 Account created', _guest, '/account-created', '/sign-in'),
    _Row('6 no route', _guest, '/nowhere', '/sign-in'),
    // Rule 1 still comes first for a guest.
    _Row('1 guest', _guest, '/dev', null, dev: true),

    // Spec 004: Change password is account-only; its own-account reset is
    // too, but never a return location (recovery-routing §1, T042).
    _Row('11 004', _signedOut, '/profile/change-password', _changeFrom),
    _Row('6 004', _guest, '/profile/change-password', _changeFrom),
    _Row('6 004 reset', _guest, '/profile/change-password/reset', '/sign-in'),
    _Row(
      '11 004 reset',
      _signedOut,
      '/profile/change-password/reset/code',
      '/sign-in',
    ),
    _Row(
      '11 004 reset, sign-in failed',
      AuthState.unauthenticated(
        reason: UnauthReason.passwordReset,
        prefillEmail: 'student@example.com',
      ),
      '/profile/change-password/reset/new-password',
      '/sign-in',
    ),
    _Row('004 signed in', _signedIn, '/profile/change-password', null),
    _Row(
      '004 signed in, reset',
      _signedIn,
      '/profile/change-password/reset/new-password',
      null,
    ),
  ];

  for (final row in rows) {
    test('rule ${row.rule}: ${row.state} on ${row.location} → '
        '${row.expected ?? 'stays'}', () {
      final guard = AuthGuard(
        authState: () => row.state,
        onboarding: OnboardingStatus(seen: row.onboardingSeen),
        isDevFlavor: row.dev ?? true,
      );

      expect(
        guard.redirectFor(Uri.parse(row.location), _matches),
        row.expected,
      );
    });
  }

  test('rule 11 wins over onboarding: an account-only link before Welcome '
      'still opens Sign in with its return location (FR-027)', () {
    final guard = AuthGuard(
      authState: () => _signedOut,
      onboarding: OnboardingStatus(seen: false),
      isDevFlavor: false,
    );
    expect(
      guard.redirectFor(Uri.parse('/applications/42'), _matches),
      '/sign-in?from=%2Fapplications%2F42',
    );
  });

  test('a return location survives the trip: Sign in with it, once signed '
      'in, opens it (rules 11 then 3)', () {
    var state = _signedOut;
    final guard = AuthGuard(
      authState: () => state,
      onboarding: OnboardingStatus(seen: true),
      isDevFlavor: false,
    );
    final signIn = guard.redirectFor(Uri.parse('/applications/42'), _matches);
    state = _signedIn;
    expect(
      guard.redirectFor(Uri.parse(signIn ?? ''), _matches),
      '/applications/42',
    );
  });

  test('a guest who signs in with Google or Apple from the apply form goes '
      'back to the form, its selection kept (spec 009 FR-006)', () {
    // The provider sign-in ends with the same session as a password one:
    // the guard sees a signed-in student on an auth route, and the `from`
    // the guest prompt carried holds the form's own location.
    const form = '/explore/programme/42/apply?university=7&university=9';
    final signIn = '/sign-in?from=${Uri.encodeComponent(form)}';
    final signUp = '/sign-up?from=${Uri.encodeComponent(form)}';
    bool matches(String path) =>
        _matches(path) || Uri.parse(path).path.startsWith('/explore/');
    var state = _guest;
    final guard = AuthGuard(
      authState: () => state,
      onboarding: OnboardingStatus(seen: true),
      isDevFlavor: false,
    );

    // The guest stays on the auth screens (rule 5) while the sheet is open.
    expect(guard.redirectFor(Uri.parse(signIn), matches), isNull);
    expect(guard.redirectFor(Uri.parse(signUp), matches), isNull);

    state = _signedIn;

    expect(guard.redirectFor(Uri.parse(signIn), matches), form);
    expect(guard.redirectFor(Uri.parse(signUp), matches), form);
    // Welcome has no return location: Explore.
    expect(guard.redirectFor(Uri.parse('/welcome'), matches), '/explore');
  });

  test('rule 8 returns to the screen on top when the location is the one '
      'shown (a screen pushed over it)', () {
    final guard = AuthGuard(
      authState: () => _expired,
      onboarding: OnboardingStatus(seen: true),
      isDevFlavor: false,
    );
    expect(
      guard.redirectFor(
        Uri.parse('/explore'),
        _matches,
        shown: Uri.parse('/applications/42'),
      ),
      '/sign-in?reason=expired&from=%2Fapplications%2F42',
    );
    // Rules 8 and 2 read it; other rules ignore it.
    expect(
      AuthGuard(
        authState: () => _signedOut,
        onboarding: OnboardingStatus(seen: true),
        isDevFlavor: false,
      ).redirectFor(
        Uri.parse('/explore'),
        _matches,
        shown: Uri.parse('/applications/42'),
      ),
      '/sign-in',
    );
  });

  test('rule 2 takes the return from the screen on top: a Create account '
      "pushed over P.1 keeps its own from (Apply's, spec 005 FR-027)", () {
    bool matches(String path) =>
        _matches(path) || Uri.parse(path).path.startsWith('/explore/');
    final guard = AuthGuard(
      authState: () => _newAccount,
      onboarding: OnboardingStatus(seen: true),
      isDevFlavor: false,
    );
    expect(
      guard.redirectFor(
        Uri.parse('/explore/programme/42'),
        matches,
        shown: Uri.parse(
          '/sign-up?from=%2Fexplore%2Fprogramme%2F42%2Fapply%3Funiversity%3D7',
        ),
      ),
      '/account-created?from=%2Fexplore%2Fprogramme%2F42%2Fapply%3Funiversity%3D7',
    );
    // A screen on top that isn't an auth screen is itself the return.
    expect(
      guard.redirectFor(
        Uri.parse('/explore'),
        matches,
        shown: Uri.parse('/applications/42'),
      ),
      '/account-created?from=%2Fapplications%2F42',
    );
  });

  test('every redirect target is a fixed point (no loop)', () {
    for (final row in rows) {
      final target = row.expected;
      if (target == null) continue;
      // After rule 2 or 3 the state that sent there is the one that stays.
      final guard = AuthGuard(
        authState: () => row.state,
        onboarding: OnboardingStatus(seen: row.onboardingSeen),
        isDevFlavor: row.dev ?? true,
      );
      expect(
        guard.redirectFor(Uri.parse(target), _matches),
        isNull,
        reason: '${row.location} → $target',
      );
    }
  });

  group('with a real router', () {
    late AuthState state;

    Future<GoRouter> pumpRouter(
      WidgetTester tester, {
      required String initial,
      bool injectMatcher = true,
    }) async {
      late final GoRouter router;
      final guard = AuthGuard(
        authState: () => state,
        onboarding: OnboardingStatus(seen: true),
        isDevFlavor: false,
        matcher: injectMatcher
            ? (path) => AuthGuard.matcherOf(router)(path)
            : null,
      );
      Widget page(String name) => Text(name, textDirection: TextDirection.ltr);
      router = GoRouter(
        initialLocation: initial,
        redirect: guard.redirect,
        routes: [
          GoRoute(path: '/explore', builder: (_, _) => page('explore')),
          GoRoute(path: '/saved', builder: (_, _) => page('saved')),
          GoRoute(path: '/sign-in', builder: (_, _) => page('sign-in')),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        WidgetsApp.router(
          routerConfig: router,
          color: const Color(0xFF000000),
        ),
      );
      await tester.pumpAndSettle();
      return router;
    }

    String location(GoRouter router) =>
        router.routerDelegate.currentConfiguration.uri.toString();

    testWidgets('signed out on /explore → /sign-in', (tester) async {
      state = _signedOut;
      final router = await pumpRouter(tester, initial: '/explore');
      expect(location(router), '/sign-in');
      expect(find.text('sign-in'), findsOneWidget);
    });

    testWidgets('signed in on /sign-in?from=/saved → /saved through the '
        "router's table", (tester) async {
      state = _signedIn;
      final router = await pumpRouter(
        tester,
        initial: '/sign-in?from=%2Fsaved',
      );
      expect(location(router), '/saved');
    });

    testWidgets('a from with no route → /explore', (tester) async {
      state = _signedIn;
      final router = await pumpRouter(
        tester,
        initial: '/sign-in?from=%2Fnowhere',
      );
      expect(location(router), '/explore');
    });

    testWidgets('with no matcher, the redirect context finds the router, '
        'even on the first redirect', (tester) async {
      state = _signedIn;
      final router = await pumpRouter(
        tester,
        initial: '/sign-in?from=%2Fsaved',
        injectMatcher: false,
      );
      expect(location(router), '/saved');
    });

    testWidgets('with no matcher and no router in context, from is dropped', (
      tester,
    ) async {
      state = _signedIn;
      final guard = AuthGuard(
        authState: () => state,
        onboarding: OnboardingStatus(seen: true),
        isDevFlavor: false,
      );
      late String? target;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            target = guard.redirect(
              context,
              GoRouterState(
                _emptyConfiguration(),
                uri: Uri.parse('/sign-in?from=%2Fsaved'),
                matchedLocation: '/sign-in',
                fullPath: '/sign-in',
                pathParameters: const {},
                pageKey: const ValueKey('sign-in'),
              ),
            );
            return const SizedBox();
          },
        ),
      );
      expect(target, '/explore');
    });
  });
}
