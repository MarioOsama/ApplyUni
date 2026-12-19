import 'dart:async';

import 'package:apply_uni_app/app/app.dart';
import 'package:apply_uni_app/app/push_highlight_channel.dart';
import 'package:apply_uni_app/app/push_tap_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../features/auth/auth_bloc_setup.dart';
import '../features/auth/auth_samples.dart';
import '../helpers/mocks.dart';

class _MockPush extends Mock implements PushRepository {}

/// How `App` places and feeds the push banner host (spec 008 T045, R13): it
/// wraps the router's navigator, and tells the host who is signed in, whether
/// the list is on top and where a tap goes. The host itself is a stand-in
/// here; its own behaviour is in `push_banner_host_test.dart`.
void main() {
  late MockLocaleCubit localeCubit;
  late AuthBloc authBloc;
  late GoRouter router;
  late bool? seenSignedIn;
  late bool Function() seenIsListOpen;
  late void Function(PushMessage) seenOnTap;
  late int builds;
  late PushTapRouter tapRouter;
  late PushHighlightChannel highlights;

  setUp(() {
    localeCubit = MockLocaleCubit();
    whenListen(
      localeCubit,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Explore page')),
        ),
        GoRoute(
          path: AppRoutes.notificationsPath,
          builder: (_, state) =>
              Scaffold(body: Text('List ${state.uri.queryParameters}')),
        ),
      ],
    );
    seenSignedIn = null;
    builds = 0;
    final push = _MockPush();
    when(
      () => push.taps,
    ).thenAnswer((_) => const Stream<PushTapIntent>.empty());
    when(push.launchTap).thenAnswer((_) async => null);
    highlights = PushHighlightChannel();
    tapRouter = PushTapRouter(
      router: router,
      authState: () => authBloc.state,
      push: push,
      highlights: highlights,
    );
  });

  tearDown(() async {
    await highlights.dispose();
    router.dispose();
  });

  Future<void> pumpApp(WidgetTester tester, {bool withHost = true}) async {
    // Built in the test's own zone: the bloc's events are async.
    authBloc = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(authBloc.close);
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      App(
        env: Env.fromMap(
          const {'FLAVOR': 'prod', 'API_BASE_URL': 'https://api.example.com'},
          expected: Flavor.prod,
        ),
        router: router,
        localeCubit: localeCubit,
        authBloc: authBloc,
        pushTapRouter: tapRouter,
        pushBannerHost: withHost
            ? ({
                required signedIn,
                required isListOpen,
                required onTap,
                required child,
              }) {
                builds++;
                seenSignedIn = signedIn;
                seenIsListOpen = isListOpen;
                seenOnTap = onTap;
                return KeyedSubtree(key: const Key('host'), child: child);
              }
            : null,
      ),
    );
    tapRouter.start();
    await tester.pumpAndSettle();
  }

  testWidgets('the host wraps the navigator, above every route', (
    tester,
  ) async {
    await pumpApp(tester);

    final host = find.byKey(const Key('host'));
    expect(host, findsOneWidget);
    expect(
      find.descendant(of: host, matching: find.byType(Navigator)),
      findsOneWidget,
    );
    expect(find.text('Explore page'), findsOneWidget);
    // Inside MaterialApp, so it has the app's localizations and theme.
    expect(
      find.descendant(of: find.byType(MaterialApp), matching: host),
      findsOneWidget,
    );
  });

  testWidgets('without a host the app is as before', (tester) async {
    await pumpApp(tester, withHost: false);

    expect(find.byKey(const Key('host')), findsNothing);
    expect(find.text('Explore page'), findsOneWidget);
  });

  testWidgets('signedIn follows the session: not for a guest or nobody, yes '
      'after a sign-in', (tester) async {
    await pumpApp(tester);
    expect(seenSignedIn, isFalse);

    authBloc.add(const AuthEvent.guestRequested());
    await tester.pumpAndSettle();
    expect(seenSignedIn, isFalse);

    authBloc.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();
    expect(authBloc.state.isSignedIn, isTrue);
    expect(seenSignedIn, isTrue);
  });

  testWidgets('a session change that leaves signedIn as it was does not '
      'rebuild the host', (tester) async {
    await pumpApp(tester);
    final before = builds;

    authBloc.add(const AuthEvent.guestRequested());
    await tester.pumpAndSettle();

    expect(builds, before);
  });

  testWidgets('isListOpen reads the router: false on Explore, true on the '
      'list, with or without a highlight', (tester) async {
    await pumpApp(tester);
    expect(seenIsListOpen(), isFalse);

    unawaited(router.push<void>(AppRoutes.notificationsLocation()));
    await tester.pumpAndSettle();
    expect(seenIsListOpen(), isTrue);

    router.pop();
    await tester.pumpAndSettle();
    expect(seenIsListOpen(), isFalse);

    unawaited(router.push<void>(AppRoutes.notificationsLocation(highlight: 3)));
    await tester.pumpAndSettle();
    expect(seenIsListOpen(), isTrue);
  });

  testWidgets('a tap opens the list with the message highlighted; back '
      'returns', (tester) async {
    await pumpApp(tester);
    authBloc.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();

    seenOnTap(const PushMessage(notificationId: 7, title: 'T'));
    await tester.pumpAndSettle();

    expect(find.text('List {highlight: 7}'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Explore page'), findsOneWidget);
  });

  testWidgets('a tap on a push with no id opens the plain list', (
    tester,
  ) async {
    await pumpApp(tester);
    authBloc.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();

    seenOnTap(const PushMessage(title: 'T'));
    await tester.pumpAndSettle();

    expect(find.text('List {}'), findsOneWidget);
  });
}
