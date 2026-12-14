// Spec 008 T047: where a tap on a push goes (R12, contracts/push-and-routing.md
// §2), on a router with the app's real session guard and stand-in pages.
import 'dart:async';

import 'package:apply_uni_app/app/push_highlight_channel.dart';
import 'package:apply_uni_app/app/push_tap_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/router_location.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../features/auth/auth_samples.dart';

class _MockPush extends Mock implements PushRepository {}

class _Refresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

const AuthState _signedIn = AuthState.authenticated(student: sampleStudent);

void main() {
  late _MockPush push;
  late StreamController<PushTapIntent> taps;
  late PushHighlightChannel channel;
  late GlobalKey<NavigatorState> rootKey;
  late _Refresh refresh;
  late GoRouter router;
  late AuthState session;
  late PushTapRouter tapRouter;
  late List<int?> requests;
  late StreamSubscription<int?> requestsSub;

  // The routes the tap can reach, as the real router has them: Explore,
  // the list (guest-allowed), Sign in and Account created.
  GoRouter buildRouter() => GoRouter(
    navigatorKey: rootKey,
    refreshListenable: refresh,
    redirect: (context, state) => AuthGuard(
      authState: () => session,
      onboarding: OnboardingStatus(seen: true, save: () async {}),
      isDevFlavor: false,
      matcher: (path) =>
          const {
            AppRoutes.explorePath,
            AppRoutes.notificationsPath,
            AppRoutes.savedPath,
            // Spec 009 R16: an application's details (a valid return location).
            // The stand-in route below has no `:id` pattern in the matcher.
          }.contains(Uri.parse(path).path) ||
          Uri.parse(path).path.startsWith('/applications/'),
    ).redirect(context, state),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
      GoRoute(
        path: AppRoutes.explorePath,
        builder: (_, _) => const Scaffold(body: Text('Explore')),
      ),
      GoRoute(
        path: AppRoutes.savedPath,
        builder: (_, _) => const Scaffold(body: Text('Saved')),
      ),
      GoRoute(
        path: AppRoutes.notificationsPath,
        parentNavigatorKey: rootKey,
        builder: (_, state) =>
            Scaffold(body: Text('List ${state.uri.queryParameters}')),
      ),
      GoRoute(
        path: AppRoutes.applicationDetailsPattern,
        parentNavigatorKey: rootKey,
        builder: (_, state) =>
            Scaffold(body: Text('Application ${state.pathParameters['id']}')),
      ),
      GoRoute(
        path: AppRoutes.signInPath,
        builder: (_, state) =>
            Scaffold(body: Text('Sign in ${state.uri.queryParameters}')),
      ),
      GoRoute(
        path: AppRoutes.accountCreatedPath,
        builder: (_, state) => Scaffold(
          body: Text('Account created ${state.uri.queryParameters}'),
        ),
      ),
    ],
  );

  setUp(() {
    push = _MockPush();
    taps = StreamController<PushTapIntent>.broadcast();
    when(() => push.taps).thenAnswer((_) => taps.stream);
    when(push.launchTap).thenAnswer((_) async => null);
    channel = PushHighlightChannel();
    requests = [];
    requestsSub = channel.requests.listen(requests.add);
    rootKey = GlobalKey<NavigatorState>();
    refresh = _Refresh();
    session = _signedIn;
    router = buildRouter();
  });

  tearDown(() async {
    await requestsSub.cancel();
    await tapRouter.dispose();
    await channel.dispose();
    await taps.close();
    router.dispose();
    refresh.dispose();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    String location = AppRoutes.explorePath,
  }) async {
    tapRouter = PushTapRouter(
      router: router,
      authState: () => session,
      push: push,
      highlights: channel,
      rootNavigator: rootKey,
    )..start();
    router.go(location);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, int? id) async {
    taps.add(PushTapIntent(notificationId: id));
    await tester.pumpAndSettle();
  }

  group('signed in, app running', () {
    testWidgets('pushes the list with the notification; back returns to '
        'where the student was', (tester) async {
      await pumpApp(tester, location: AppRoutes.savedPath);

      await tap(tester, 7);
      expect(find.text('List {highlight: 7}'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets("the banner's tap goes the same way", (tester) async {
      await pumpApp(tester);

      tapRouter.handle(const PushTapIntent(notificationId: 12));
      await tester.pumpAndSettle();

      expect(find.text('List {highlight: 12}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });

    testWidgets('no id, or an id that is not a positive integer, opens the '
        'plain list', (tester) async {
      await pumpApp(tester);

      for (final id in <int?>[null, 0, -4]) {
        await tap(tester, id);
        expect(find.text('List {}'), findsOneWidget, reason: 'id $id');
        router.pop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a sheet open on the root navigator is closed first', (
      tester,
    ) async {
      await pumpApp(tester);
      final context = tester.element(find.text('Explore'));
      unawaited(
        showModalBottomSheet<void>(
          context: context,
          useRootNavigator: true,
          builder: (_) => const SizedBox(height: 100, child: Text('Sheet')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sheet'), findsOneWidget);

      await tap(tester, 3);

      expect(find.text('Sheet'), findsNothing);
      expect(find.text('List {highlight: 3}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });
  });

  group('a tap while the list is already open', () {
    testWidgets('does not stack a second list: the open list is asked to '
        'run the highlight flow again, whatever the id', (tester) async {
      await pumpApp(tester);
      await tap(tester, 7);
      expect(requests, isEmpty);

      await tap(tester, 9);
      await tap(tester, 9);
      await tap(tester, null);

      expect(requests, [9, 9, null]);
      // Still one list on top of Explore.
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });

    testWidgets('several taps in a row, before the router has settled, end '
        'with one list and the last request', (tester) async {
      await pumpApp(tester);

      taps
        ..add(const PushTapIntent(notificationId: 1))
        ..add(const PushTapIntent(notificationId: 2))
        ..add(const PushTapIntent(notificationId: 3));
      await tester.pumpAndSettle();

      expect(find.text('List {highlight: 1}'), findsOneWidget);
      expect(requests, [2, 3]);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });

    testWidgets('the top of the stack is what counts: the delegate keeps '
        'the location of the screen below', (tester) async {
      await pumpApp(tester);
      await tap(tester, 7);

      expect(router.topLocation.path, AppRoutes.notificationsPath);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.explorePath,
      );
    });
  });

  group('launched by the tap', () {
    testWidgets('opens Explore first and the list on top: back leads to '
        'Explore', (tester) async {
      when(
        push.launchTap,
      ).thenAnswer((_) async => const PushTapIntent(notificationId: 5));

      await pumpApp(tester, location: '/');

      expect(find.text('List {highlight: 5}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });

    testWidgets('is asked once, after the first frame', (tester) async {
      tapRouter = PushTapRouter(
        router: router,
        authState: () => session,
        push: push,
        highlights: channel,
      )..start();
      verifyNever(push.launchTap);

      router.go(AppRoutes.explorePath);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      verify(push.launchTap).called(1);
    });

    testWidgets('with no session sends to Sign in, returning to the list', (
      tester,
    ) async {
      session = const AuthState.unauthenticated();
      when(
        push.launchTap,
      ).thenAnswer((_) async => const PushTapIntent(notificationId: 5));

      await pumpApp(tester, location: '/');

      expect(
        find.text('Sign in {from: /notifications?highlight=5}'),
        findsOneWidget,
      );
    });
  });

  group('held until the app is up', () {
    testWidgets('a tap that arrives before the first frame waits for it, '
        'and only the latest is handled', (tester) async {
      tapRouter = PushTapRouter(
        router: router,
        authState: () => session,
        push: push,
        highlights: channel,
        rootNavigator: rootKey,
      )..start();
      router.go(AppRoutes.explorePath);
      taps
        ..add(const PushTapIntent(notificationId: 1))
        ..add(const PushTapIntent(notificationId: 2));
      await tester.pump();
      expect(router.routerDelegate.currentConfiguration.isEmpty, isTrue);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(find.text('List {highlight: 2}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });

    testWidgets('the launch tap goes first, a held tap after it', (
      tester,
    ) async {
      when(
        push.launchTap,
      ).thenAnswer((_) async => const PushTapIntent(notificationId: 1));
      tapRouter = PushTapRouter(
        router: router,
        authState: () => session,
        push: push,
        highlights: channel,
        rootNavigator: rootKey,
      )..start();
      taps.add(const PushTapIntent(notificationId: 2));
      router.go(AppRoutes.explorePath);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      // The launch pushed the list; the held tap found it open.
      expect(find.text('List {highlight: 1}'), findsOneWidget);
      expect(requests, [2]);
    });

    testWidgets('a tap handled before start-up completes is held too', (
      tester,
    ) async {
      tapRouter = PushTapRouter(
        router: router,
        authState: () => session,
        push: push,
        highlights: channel,
      );
      router.go(AppRoutes.explorePath);

      tapRouter.handle(const PushTapIntent(notificationId: 4));
      expect(router.routerDelegate.currentConfiguration.isEmpty, isTrue);

      tapRouter.start();
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('List {highlight: 4}'), findsOneWidget);
    });
  });

  group('no student signed in', () {
    testWidgets('signed out: Sign in with the list as the return location', (
      tester,
    ) async {
      session = const AuthState.unauthenticated();
      await pumpApp(tester, location: AppRoutes.signInPath);

      await tap(tester, 7);

      expect(
        find.text('Sign in {from: /notifications?highlight=7}'),
        findsOneWidget,
      );
    });

    testWidgets('signed out with an invalid id: the return location is the '
        'plain list', (tester) async {
      session = const AuthState.unauthenticated();
      await pumpApp(tester, location: AppRoutes.signInPath);

      await tap(tester, 0);

      expect(find.text('Sign in {from: /notifications}'), findsOneWidget);
    });

    testWidgets('an expired session says so on Sign in', (tester) async {
      session = const AuthState.unauthenticated(reason: UnauthReason.expired);
      await pumpApp(tester, location: AppRoutes.signInPath);

      await tap(tester, 7);

      expect(
        find.text(
          'Sign in {reason: expired, from: /notifications?highlight=7}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('after signing in the guard returns to the list with the '
        'notification', (tester) async {
      session = const AuthState.unauthenticated();
      await pumpApp(tester, location: AppRoutes.signInPath);
      await tap(tester, 7);

      session = _signedIn;
      refresh.ping();
      await tester.pumpAndSettle();

      expect(find.text('List {highlight: 7}'), findsOneWidget);
    });

    testWidgets('a guest gets the list page with no highlight', (
      tester,
    ) async {
      session = const AuthState.guest();
      await pumpApp(tester);

      await tap(tester, 7);

      expect(find.text('List {}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });
  });

  testWidgets('a new account still on Account created: the list is the '
      'return location', (tester) async {
    session = const AuthState.authenticated(
      student: sampleStudent,
      isNewAccount: true,
    );
    await pumpApp(tester, location: AppRoutes.accountCreatedPath);

    await tap(tester, 7);

    expect(
      find.text('Account created {from: /notifications?highlight=7}'),
      findsOneWidget,
    );
    // One Account created, not two.
    expect(router.canPop(), isFalse);
  });

  testWidgets('a new account still on Account created: a status push '
      'returns to its application, with one Account created', (tester) async {
    session = const AuthState.authenticated(
      student: sampleStudent,
      isNewAccount: true,
    );
    await pumpApp(tester, location: AppRoutes.accountCreatedPath);

    taps.add(
      const PushTapIntent(notificationId: 7, contentType: 3, value: '25'),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Account created {from: /applications/25}'),
      findsOneWidget,
    );
    expect(router.canPop(), isFalse);
  });

  testWidgets('after dispose a tap does nothing', (tester) async {
    await pumpApp(tester);
    unawaited(tapRouter.dispose());
    await tester.pump();

    taps.add(const PushTapIntent(notificationId: 7));
    await tester.pumpAndSettle();

    expect(find.text('Explore'), findsOneWidget);
  });

  // PROVISIONAL (spec 009 R16): the push is built from the backend guide's
  // description (`contentType` 3, the application's id as `value`).
  group('an application-status push (spec 009 FR-059, PROVISIONAL)', () {
    const status = PushTapIntent(
      notificationId: 7,
      contentType: 3,
      value: '25',
    );

    testWidgets('signed in, app running: the details open over the list, '
        'and back leads to the list, then to where the student was', (
      tester,
    ) async {
      await pumpApp(tester, location: AppRoutes.savedPath);

      taps.add(status);
      await tester.pumpAndSettle();
      expect(find.text('Application 25'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('List {highlight: 7}'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets("the banner's tap goes the same way", (tester) async {
      await pumpApp(tester);

      tapRouter.handle(status);
      await tester.pumpAndSettle();

      expect(find.text('Application 25'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('List {highlight: 7}'), findsOneWidget);
    });

    testWidgets('the list is already open: it is not stacked again, the '
        'highlight flow runs and the details open over it', (tester) async {
      await pumpApp(tester);
      await tap(tester, 3);

      taps.add(status);
      await tester.pumpAndSettle();

      expect(requests, [7]);
      expect(find.text('Application 25'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('List {highlight: 3}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });

    testWidgets('the same application already open is not stacked again', (
      tester,
    ) async {
      await pumpApp(tester);
      taps.add(status);
      await tester.pumpAndSettle();

      taps.add(status);
      await tester.pumpAndSettle();

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('List {highlight: 7}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });

    testWidgets('launched by the tap (app was closed): Explore, the list, '
        'then the details', (tester) async {
      when(push.launchTap).thenAnswer((_) async => status);

      await pumpApp(tester, location: '/');

      expect(find.text('Application 25'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('List {highlight: 7}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
    });

    testWidgets('a tap held before the first frame opens the details too', (
      tester,
    ) async {
      tapRouter = PushTapRouter(
        router: router,
        authState: () => session,
        push: push,
        highlights: channel,
        rootNavigator: rootKey,
      )..start();
      router.go(AppRoutes.explorePath);
      taps.add(status);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(find.text('Application 25'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('List {highlight: 7}'), findsOneWidget);
    });

    testWidgets('signed out: Sign in with the details as the return '
        'location, and the student lands on them after signing in', (
      tester,
    ) async {
      session = const AuthState.unauthenticated();
      await pumpApp(tester, location: AppRoutes.signInPath);

      await tap(tester, 7); // plain tap: the list is the return location
      expect(
        find.text('Sign in {from: /notifications?highlight=7}'),
        findsOneWidget,
      );

      taps.add(status);
      await tester.pumpAndSettle();
      expect(find.text('Sign in {from: /applications/25}'), findsOneWidget);

      session = _signedIn;
      refresh.ping();
      await tester.pumpAndSettle();
      expect(find.text('Application 25'), findsOneWidget);
    });

    testWidgets('an expired session says so on Sign in, and keeps the '
        'return location', (tester) async {
      session = const AuthState.unauthenticated(reason: UnauthReason.expired);
      await pumpApp(tester, location: AppRoutes.signInPath);

      taps.add(status);
      await tester.pumpAndSettle();

      expect(
        find.text('Sign in {reason: expired, from: /applications/25}'),
        findsOneWidget,
      );
    });

    testWidgets('launched signed out: Sign in with the details as the '
        'return location', (tester) async {
      session = const AuthState.unauthenticated();
      when(push.launchTap).thenAnswer((_) async => status);

      await pumpApp(tester, location: '/');

      expect(find.text('Sign in {from: /applications/25}'), findsOneWidget);
    });

    testWidgets('a guest gets the list page and no application', (
      tester,
    ) async {
      session = const AuthState.guest();
      await pumpApp(tester);

      taps.add(status);
      await tester.pumpAndSettle();

      expect(find.text('List {}'), findsOneWidget);
      expect(find.textContaining('Application'), findsNothing);
    });

    testWidgets('another kind, a GUID or a bad value opens the list only', (
      tester,
    ) async {
      await pumpApp(tester);

      for (final intent in const [
        PushTapIntent(notificationId: 7, contentType: 6, value: '25'),
        PushTapIntent(notificationId: 7, contentType: 3, value: 'f47ac10b'),
        PushTapIntent(notificationId: 7, contentType: 3, value: '0'),
        PushTapIntent(notificationId: 7, contentType: 3),
      ]) {
        taps.add(intent);
        await tester.pumpAndSettle();
        expect(find.text('List {highlight: 7}'), findsOneWidget);
        expect(find.textContaining('Application'), findsNothing);
        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('Explore'), findsOneWidget);
      }
    });

    testWidgets('a status push with no notification id still opens the '
        'application over a plain list', (tester) async {
      await pumpApp(tester);

      tapRouter.handle(
        const PushTapIntent(contentType: 3, value: '25'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Application 25'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('List {}'), findsOneWidget);
    });
  });
}
