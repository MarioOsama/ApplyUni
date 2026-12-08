import 'dart:async';

import 'package:apply_uni_app/app/notifications_lifecycle_binding.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/cancel_pending_push_address_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/ensure_notification_channel_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/prefetch_push_address_usecase.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../features/auth/auth_bloc_setup.dart';
import '../features/auth/auth_samples.dart';
import '../helpers/mocks.dart';

class _MockLoadNotifications extends Mock implements LoadNotificationsUseCase {}

/// The router's location as the binding sees it: it notifies on every move,
/// the same location included, as the router's delegate does.
class _Location extends ChangeNotifier {
  String path = AppRoutes.signInPath;

  void go(String next) {
    path = next;
    notifyListeners();
  }
}

class _MockPrefetch extends Mock implements PrefetchPushAddressUseCase {}

class _MockPush extends Mock implements PushRepository {}

class _MockEnsureChannel extends Mock
    implements EnsureNotificationChannelUseCase {}

/// The binding that keeps the notifications fresh (spec 008 T035, R19): each
/// trigger loads for a signed-in student, none loads for a guest. It also
/// fetches the push address early for anyone (T038, R7) and renames the
/// Android channel when the language changes.
void main() {
  late _MockLoadNotifications load;
  late MockWatchConnectivityUseCase watchConnectivity;
  late StreamController<ConnectivityStatus> connectivity;
  late AuthBloc auth;
  late _MockPrefetch prefetch;
  late _MockPush push;
  late bool pending;
  late int cancelsUntilSuccess;
  late _MockEnsureChannel ensureChannel;
  late MockLocaleCubit localeCubit;
  late StreamController<LocaleState> languages;
  late _Location location;

  const signedIn = AuthState.authenticated(student: sampleStudent);

  setUpAll(() {
    registerFallbackValue(const LoadNotificationsParams());
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    load = _MockLoadNotifications();
    watchConnectivity = MockWatchConnectivityUseCase();
    connectivity = StreamController<ConnectivityStatus>();
    when(() => load(any())).thenAnswer(
      (_) async => const Left(Failure.unknown()),
    );
    when(() => watchConnectivity(any())).thenAnswer((_) => connectivity.stream);
    prefetch = _MockPrefetch();
    when(() => prefetch(any())).thenAnswer((_) async => const Right(unit));
    // A push service whose cancel fails until `cancelsUntilSuccess` reaches
    // zero, and whose flag clears when it succeeds, as the repository's does.
    push = _MockPush();
    pending = false;
    cancelsUntilSuccess = 0;
    when(() => push.hasPendingCancel).thenAnswer((_) => pending);
    when(push.cancelPendingAddress).thenAnswer((_) async {
      if (cancelsUntilSuccess > 0) {
        cancelsUntilSuccess--;
      } else {
        pending = false;
      }
    });
    ensureChannel = _MockEnsureChannel();
    when(() => ensureChannel(any())).thenAnswer((_) async => const Right(unit));
    languages = StreamController<LocaleState>.broadcast();
    localeCubit = MockLocaleCubit();
    whenListen(
      localeCubit,
      languages.stream,
      initialState: const LocaleState(),
    );
    location = _Location();
  });

  tearDown(() async {
    await connectivity.close();
    await languages.close();
    location.dispose();
    await auth.close();
  });

  Future<void> pumpBinding(WidgetTester tester, AuthState initial) async {
    auth = testAuthBloc(initial);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<LocaleCubit>.value(value: localeCubit),
        ],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: NotificationsLifecycleBinding(
            loadNotifications: load,
            watchConnectivity: watchConnectivity,
            prefetchAddress: prefetch,
            cancelPendingAddress: CancelPendingPushAddressUseCase(push),
            ensureChannel: ensureChannel,
            locationChanges: location,
            currentPath: () => location.path,
            child: const Text('app'),
          ),
        ),
      ),
    );
  }

  // The calls so far, and what they asked for.
  List<LoadNotificationsParams> calls() =>
      verify(() => load(captureAny())).captured.cast<LoadNotificationsParams>();

  void noCalls() => verifyNever(() => load(any()));

  Future<void> lifecycle(WidgetTester tester, AppLifecycleState state) async {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }

  Future<void> connectivityIs(
    WidgetTester tester,
    ConnectivityStatus status,
  ) async {
    connectivity.add(status);
    await tester.pump();
  }

  group('a signed-in student', () {
    testWidgets('app start: one load after the first frame, not forced', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();

      expect(calls(), [const LoadNotificationsParams()]);
    });

    testWidgets('the first frame does not wait for the load', (tester) async {
      final pending = Completer<Either<Failure, NotificationsSnapshot>>();
      when(() => load(any())).thenAnswer((_) => pending.future);

      await pumpBinding(tester, signedIn);
      await tester.pump();

      expect(find.text('app'), findsOneWidget);
    });

    testWidgets('resume: a load, not forced (the store throttles it)', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      await lifecycle(tester, AppLifecycleState.inactive);
      await lifecycle(tester, AppLifecycleState.paused);
      noCalls();
      await lifecycle(tester, AppLifecycleState.resumed);

      expect(calls(), [const LoadNotificationsParams()]);
    });

    testWidgets('pausing and going inactive load nothing', (tester) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      await lifecycle(tester, AppLifecycleState.inactive);
      await lifecycle(tester, AppLifecycleState.hidden);
      await lifecycle(tester, AppLifecycleState.paused);
      await lifecycle(tester, AppLifecycleState.detached);

      noCalls();
    });

    testWidgets('connectivity regained: offline, then online, loads once', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      await connectivityIs(tester, ConnectivityStatus.offline);
      noCalls();
      await connectivityIs(tester, ConnectivityStatus.online);

      expect(calls(), [const LoadNotificationsParams()]);

      // Online again is not a change.
      await connectivityIs(tester, ConnectivityStatus.online);
      noCalls();
    });

    testWidgets('connectivity: the status at start is not "regained"', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      await connectivityIs(tester, ConnectivityStatus.online);

      noCalls();
    });

    testWidgets('started offline, then online: regained', (tester) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      await connectivityIs(tester, ConnectivityStatus.offline);
      await connectivityIs(tester, ConnectivityStatus.online);
      await connectivityIs(tester, ConnectivityStatus.offline);
      await connectivityIs(tester, ConnectivityStatus.online);

      expect(calls(), hasLength(2));
    });

    testWidgets('a connectivity error neither loads nor ends the listening', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      connectivity.addError(Exception('platform'));
      await tester.pump();
      await connectivityIs(tester, ConnectivityStatus.offline);
      await connectivityIs(tester, ConnectivityStatus.online);

      expect(calls(), hasLength(1));
    });

    testWidgets('a new account state of the same session loads nothing', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      auth.add(const AuthEvent.welcomeAcknowledged());
      await tester.pump();

      noCalls();
    });

    testWidgets('after the widget goes away it listens to nothing', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      await tester.pumpWidget(const SizedBox());
      await lifecycle(tester, AppLifecycleState.resumed);

      noCalls();
      expect(connectivity.hasListener, isFalse);
    });
  });

  group('signing in (R19)', () {
    testWidgets('from signed out: a forced load, once', (tester) async {
      await pumpBinding(tester, const AuthState.unauthenticated());
      await tester.pump();
      noCalls();

      auth.add(AuthEvent.signedIn(sampleSession));
      await tester.pump();

      expect(calls(), [const LoadNotificationsParams(force: true)]);
    });

    testWidgets('from guest mode: a forced load', (tester) async {
      await pumpBinding(tester, const AuthState.guest());
      await tester.pump();
      noCalls();

      auth.add(AuthEvent.signedIn(sampleSession));
      await tester.pump();

      expect(calls(), [const LoadNotificationsParams(force: true)]);
    });

    testWidgets('a new account is a sign-in too', (tester) async {
      await pumpBinding(tester, const AuthState.unauthenticated());
      await tester.pump();

      auth.add(AuthEvent.accountCreated(sampleSession));
      await tester.pump();

      expect(calls(), [const LoadNotificationsParams(force: true)]);
    });

    testWidgets('after the sign-in the later triggers load too', (
      tester,
    ) async {
      await pumpBinding(tester, const AuthState.unauthenticated());
      await tester.pump();
      auth.add(AuthEvent.signedIn(sampleSession));
      await tester.pump();
      calls();

      await lifecycle(tester, AppLifecycleState.resumed);
      await connectivityIs(tester, ConnectivityStatus.offline);
      await connectivityIs(tester, ConnectivityStatus.online);

      expect(calls(), hasLength(2));
    });
  });

  group('nobody signed in loads nothing (FR-032)', () {
    for (final initial in [
      const AuthState.guest(),
      const AuthState.unauthenticated(),
    ]) {
      testWidgets('${initial.runtimeType}: not on start, resume or '
          'connectivity', (tester) async {
        await pumpBinding(tester, initial);
        await tester.pump();

        await lifecycle(tester, AppLifecycleState.paused);
        await lifecycle(tester, AppLifecycleState.resumed);
        await connectivityIs(tester, ConnectivityStatus.offline);
        await connectivityIs(tester, ConnectivityStatus.online);

        noCalls();
      });
    }

    testWidgets('after signing out: resume and connectivity load nothing', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      auth.add(const AuthEvent.signOutRequested());
      await tester.pumpAndSettle();
      await lifecycle(tester, AppLifecycleState.resumed);
      await connectivityIs(tester, ConnectivityStatus.offline);
      await connectivityIs(tester, ConnectivityStatus.online);

      noCalls();
    });

    testWidgets('a session that expired loads nothing on resume', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      calls();

      auth.add(const AuthEvent.sessionExpired());
      await tester.pumpAndSettle();
      await lifecycle(tester, AppLifecycleState.resumed);

      noCalls();
    });
  });

  // The push address is fetched into memory for anyone: it sends nothing.
  group('the early push address fetch (T038, R7)', () {
    void prefetchCalls(int count) =>
        verify(() => prefetch(any())).called(count);

    for (final entry in {
      'signed in': signedIn,
      'a guest': const AuthState.guest(),
      'nobody signed in': const AuthState.unauthenticated(),
    }.entries) {
      testWidgets('${entry.key}: on app start, after the first frame', (
        tester,
      ) async {
        await pumpBinding(tester, entry.value);
        await tester.pump();

        prefetchCalls(1);
      });

      testWidgets('${entry.key}: on resume, not on pause or inactive', (
        tester,
      ) async {
        await pumpBinding(tester, entry.value);
        await tester.pump();
        clearInteractions(prefetch);

        await lifecycle(tester, AppLifecycleState.inactive);
        await lifecycle(tester, AppLifecycleState.hidden);
        await lifecycle(tester, AppLifecycleState.paused);
        verifyNever(() => prefetch(any()));
        await lifecycle(tester, AppLifecycleState.resumed);

        prefetchCalls(1);
      });
    }

    testWidgets('Explore coming on screen fetches it: from another tab, '
        'and from a screen above Explore', (tester) async {
      await pumpBinding(tester, const AuthState.guest());
      await tester.pump();
      clearInteractions(prefetch);

      location.go(AppRoutes.explorePath);
      await tester.pump();
      prefetchCalls(1);
      clearInteractions(prefetch);

      location.go(AppRoutes.savedPath);
      await tester.pump();
      verifyNever(() => prefetch(any()));
      location.go(AppRoutes.explorePath);
      await tester.pump();
      prefetchCalls(1);
      clearInteractions(prefetch);

      // A screen opened over Explore, and back.
      location.go('${AppRoutes.explorePath}/universities');
      await tester.pump();
      verifyNever(() => prefetch(any()));
      location.go(AppRoutes.explorePath);
      await tester.pump();
      prefetchCalls(1);
    });

    testWidgets('a change that stays on Explore fetches nothing', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      location.go(AppRoutes.explorePath);
      await tester.pump();
      clearInteractions(prefetch);

      // The router notifies again for a move within Explore.
      location.go(AppRoutes.explorePath);
      await tester.pump();

      verifyNever(() => prefetch(any()));
    });

    testWidgets('other screens fetch nothing', (tester) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      clearInteractions(prefetch);

      for (final path in [
        AppRoutes.savedPath,
        AppRoutes.notificationsPath,
        AppRoutes.signInPath,
      ]) {
        location.go(path);
        await tester.pump();
      }

      verifyNever(() => prefetch(any()));
    });

    testWidgets('after the widget goes away it listens to no location', (
      tester,
    ) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      clearInteractions(prefetch);

      await tester.pumpWidget(const SizedBox());
      location.go(AppRoutes.explorePath);

      verifyNever(() => prefetch(any()));
    });

    testWidgets('signing in does not fetch again by itself', (tester) async {
      await pumpBinding(tester, const AuthState.unauthenticated());
      await tester.pump();
      clearInteractions(prefetch);

      auth.add(AuthEvent.signedIn(sampleSession));
      await tester.pump();

      verifyNever(() => prefetch(any()));
    });
  });

  // Creating a channel again under its id renames it: the Android channel
  // follows the app's language (R16).
  group('the Android channel follows the language', () {
    String nameOf(AppLanguage language) =>
        lookupAppLocalizations(language.locale).notificationsChannelName;

    for (final entry in {
      'signed in': signedIn,
      'a guest': const AuthState.guest(),
      'nobody signed in': const AuthState.unauthenticated(),
    }.entries) {
      testWidgets('${entry.key}: a language change renames it', (
        tester,
      ) async {
        await pumpBinding(tester, entry.value);
        await tester.pump();
        // The start language is bootstrap's job.
        verifyNever(() => ensureChannel(any()));

        languages.add(const LocaleState(language: AppLanguage.ar));
        await tester.pump();

        verify(() => ensureChannel(nameOf(AppLanguage.ar))).called(1);
        expect(nameOf(AppLanguage.ar), isNot(nameOf(AppLanguage.en)));
      });
    }

    testWidgets('back to English renames it again; the same language does '
        'nothing', (tester) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();

      languages.add(const LocaleState(language: AppLanguage.ar));
      await tester.pump();
      languages.add(const LocaleState(language: AppLanguage.ar));
      await tester.pump();
      languages.add(const LocaleState());
      await tester.pump();

      verifyInOrder([
        () => ensureChannel(nameOf(AppLanguage.ar)),
        () => ensureChannel(nameOf(AppLanguage.en)),
      ]);
      verifyNoMoreInteractions(ensureChannel);
    });
  });

  // A sign-out that could not cancel the address (offline) leaves the cancel
  // owed; the same triggers retry it until it works (T042, FR-028, R7).
  group('the pending cancel (T042)', () {
    void cancels(int count) => verify(push.cancelPendingAddress).called(count);

    void neverCancels() => verifyNever(push.cancelPendingAddress);

    for (final entry in {
      'a guest': const AuthState.guest(),
      'nobody signed in': const AuthState.unauthenticated(),
    }.entries) {
      testWidgets('${entry.key}: on start, on resume and when connectivity '
          'is regained, until it succeeds', (tester) async {
        pending = true;
        cancelsUntilSuccess = 2;
        await pumpBinding(tester, entry.value);
        await tester.pump();
        cancels(1); // start: fails, still pending

        await lifecycle(tester, AppLifecycleState.resumed);
        cancels(1); // resume: fails, still pending

        await connectivityIs(tester, ConnectivityStatus.offline);
        await connectivityIs(tester, ConnectivityStatus.online);
        cancels(1); // regained: succeeds
        expect(pending, isFalse);

        // Stopped: no more calls to the push service.
        await lifecycle(tester, AppLifecycleState.resumed);
        await connectivityIs(tester, ConnectivityStatus.offline);
        await connectivityIs(tester, ConnectivityStatus.online);
        neverCancels();
      });
    }

    testWidgets('nothing pending: no cancel on any trigger', (tester) async {
      await pumpBinding(tester, const AuthState.unauthenticated());
      await tester.pump();
      await lifecycle(tester, AppLifecycleState.resumed);
      await connectivityIs(tester, ConnectivityStatus.offline);
      await connectivityIs(tester, ConnectivityStatus.online);

      neverCancels();
    });

    testWidgets('signed in: never, on start, resume or connectivity', (
      tester,
    ) async {
      pending = true;
      await pumpBinding(tester, signedIn);
      await tester.pump();
      await lifecycle(tester, AppLifecycleState.resumed);
      await connectivityIs(tester, ConnectivityStatus.offline);
      await connectivityIs(tester, ConnectivityStatus.online);

      neverCancels();
    });

    testWidgets('a sign-in handles the flag itself: it retries nothing', (
      tester,
    ) async {
      pending = true;
      await pumpBinding(tester, signedIn);
      await tester.pump();
      auth.add(AuthEvent.signedIn(sampleSession));
      await tester.pump();

      neverCancels();
    });

    testWidgets('after signing out, the next trigger retries', (tester) async {
      await pumpBinding(tester, signedIn);
      await tester.pump();
      // The sign-out's own cancel failed offline.
      pending = true;
      cancelsUntilSuccess = 1;

      auth.add(const AuthEvent.signOutRequested());
      await tester.pumpAndSettle();
      neverCancels(); // the scope starts the first cancel, not the binding
      await lifecycle(tester, AppLifecycleState.resumed);
      cancels(1);
      await connectivityIs(tester, ConnectivityStatus.offline);
      await connectivityIs(tester, ConnectivityStatus.online);
      cancels(1);
      expect(pending, isFalse);
    });

    testWidgets('only an offline to online change counts as regained', (
      tester,
    ) async {
      pending = true;
      cancelsUntilSuccess = 99;
      await pumpBinding(tester, const AuthState.unauthenticated());
      await tester.pump();
      clearInteractions(push);

      await connectivityIs(tester, ConnectivityStatus.online);
      await connectivityIs(tester, ConnectivityStatus.online);

      neverCancels();
    });

    testWidgets('the cancel goes before the early address fetch', (
      tester,
    ) async {
      pending = true;
      await pumpBinding(tester, const AuthState.unauthenticated());
      await tester.pump();

      verifyInOrder([() => push.cancelPendingAddress(), () => prefetch(any())]);
    });
  });
}
