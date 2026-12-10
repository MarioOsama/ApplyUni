// Contact us on the app's real router with the real auth pages (spec 009 US7,
// T061 and T062): a guest's text survives the trip to Sign in and back, and a
// guest's 401 is never an expiry. The second group runs the real API stack
// (interceptors, repository, cubit) over a scripted server.
import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/contact/data/datasources/contact_remote_data_source.dart';
import 'package:apply_uni_app/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:apply_uni_app/features/contact/domain/usecases/send_contact_message_usecase.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/pages/contact_page.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_needs_account_card.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_api_harness.dart';
import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../features/auth/sign_up_test_setup.dart';
import '../../features/contact/contact_fixtures.dart';
import '../../features/contact/contact_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_applications.dart';
import '../../helpers/no_documents.dart';
import '../../helpers/no_saved.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  late AuthBloc authBloc;
  late GoRouter router;
  late FakeContact fake;

  setUp(() {
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivity);
    registerFakeExplore();
    registerNoSaved();
    registerNoDocuments();
    registerFakeProfile();
    registerNoApplications();
    registerFakeSignIn(sl);
    registerFakeSignUp(sl);
    fake = FakeContact();
  });

  tearDown(sl.reset);

  /// The app's router after a cold start in [initial].
  Future<void> pumpApp(
    WidgetTester tester,
    AuthState initial, {
    MockAuthRepository? repository,
  }) async {
    authBloc = testAuthBloc(initial, repository: repository);
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      guards: [
        AuthGuard(
          authState: () => authBloc.state,
          onboarding: OnboardingStatus(seen: true),
          isDevFlavor: false,
        ),
      ],
      refreshListenable: refresh,
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
  }

  /// The location of the screen on top, pushed or not.
  String top() => router.routerDelegate.state.uri.toString();

  Finder input(String label) => find.descendant(
    of: find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate(
        (w) => w is AppTextField || w is AppPhoneField,
      ),
    ),
    matching: find.byType(TextField),
  );
  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(input(label)).controller?.text ?? '';
  Finder sendButton() => find.ancestor(
    of: find.text(_en.contactSend),
    matching: find.byType(AppButton),
  );

  Future<void> fillIn(WidgetTester tester) async {
    await tester.enterText(input(_en.contactNameLabel), 'Omar Hassan');
    await tester.enterText(input(_en.signUpPhoneLabel), '1001234567');
    await tester.enterText(input(_en.contactMessageLabel), 'Hello there');
    await tester.pump();
  }

  Future<void> tapSend(WidgetTester tester) async {
    await tester.ensureVisible(sendButton());
    await tester.tap(sendButton());
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  /// A guest on Contact us, opened from ST.2's row as a student would.
  Future<void> openContactFromProfile(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(AppTab.profile.label(_en)),
      ),
    );
    await tester.pumpAndSettle();
    // The row's title is isolated for its direction.
    await tapText(tester, isolate(_en.contactTitle));
  }

  group('over fake use cases', () {
    setUp(registerFakeContact);

    testWidgets('a guest: ST.2 → Contact us → Send refused → CT.9 → Sign in '
        '→ back on /contact with the text kept and Send in place of the '
        'card (spec 009 FR-052a)', (tester) async {
      // registerFakeContact made its own fake; use the one under test.
      await sl.unregister<ContactCubit>();
      sl.registerFactory<ContactCubit>(fake.cubit);
      fake.answerWith(ContactOutcome.needsAccount);
      await pumpApp(tester, const AuthState.guest());

      await openContactFromProfile(tester);
      expect(top(), AppRoutes.contactPath);
      expect(find.byType(ContactPage), findsOneWidget);
      await fillIn(tester);
      await tapSend(tester);
      expect(find.byType(ContactNeedsAccountCard), findsOneWidget);

      await tapText(tester, _en.guestPromptSignIn);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        top(),
        AppRoutes.withFrom(AppRoutes.signInPath, AppRoutes.contactPath),
      );

      fake
        ..student = contactStudent
        ..answerWith(ContactOutcome.sent);
      authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();

      expect(top(), AppRoutes.contactPath);
      expect(find.byType(SignInPage), findsNothing);
      expect(find.byType(ContactPage), findsOneWidget);
      expect(find.byType(ContactNeedsAccountCard), findsNothing);
      expect(textOf(tester, _en.contactNameLabel), 'Omar Hassan');
      expect(textOf(tester, _en.signUpPhoneLabel), '1001234567');
      expect(textOf(tester, _en.contactMessageLabel), 'Hello there');
      expect(sendButton(), findsOneWidget);

      await tapSend(tester);
      expect(find.text(_en.contactSentTitle), findsOneWidget);
      // Done closes the page, back to the Profile tab it came from.
      await tapText(tester, _en.contactDone);
      expect(find.byType(ContactPage), findsNothing);
    });

    testWidgets("a guest's typed name and message stay, and an empty phone "
        'is filled in from the profile once signed in', (tester) async {
      await sl.unregister<ContactCubit>();
      sl.registerFactory<ContactCubit>(fake.cubit);
      fake.answerWith(ContactOutcome.needsAccount);
      await pumpApp(tester, const AuthState.guest());
      await openContactFromProfile(tester);
      await fillIn(tester);
      await tapSend(tester);
      await tester.enterText(input(_en.signUpPhoneLabel), '');
      await tester.pump();

      await tapText(tester, _en.guestPromptSignIn);
      fake.student = contactStudent;
      authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();

      expect(top(), AppRoutes.contactPath);
      expect(textOf(tester, _en.contactNameLabel), 'Omar Hassan');
      expect(textOf(tester, _en.contactMessageLabel), 'Hello there');
      expect(textOf(tester, _en.signUpPhoneLabel), '1001234567');
      expect(find.text(_en.contactPrefilledNote), findsOneWidget);
    });

    testWidgets('a guest backing out of Sign in returns to CT.9 with the '
        'text', (tester) async {
      await sl.unregister<ContactCubit>();
      sl.registerFactory<ContactCubit>(fake.cubit);
      fake.answerWith(ContactOutcome.needsAccount);
      await pumpApp(tester, const AuthState.guest());
      await openContactFromProfile(tester);
      await fillIn(tester);
      await tapSend(tester);

      await tapText(tester, _en.guestPromptSignIn);
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();

      expect(top(), AppRoutes.contactPath);
      expect(find.byType(ContactNeedsAccountCard), findsOneWidget);
      expect(textOf(tester, _en.contactMessageLabel), 'Hello there');
      // Nothing is left over for a later visit.
      expect(fake.draftStore.take(), isNull);
    });

    testWidgets('Create an account opens Sign up returning to the form, and '
        'backing out leaves CT.9 with the text', (tester) async {
      await sl.unregister<ContactCubit>();
      sl.registerFactory<ContactCubit>(fake.cubit);
      fake.answerWith(ContactOutcome.needsAccount);
      await pumpApp(tester, const AuthState.guest());
      await openContactFromProfile(tester);
      await fillIn(tester);
      await tapSend(tester);

      await tapText(tester, _en.accountPromptCreateAccount);
      expect(
        top(),
        AppRoutes.withFrom(AppRoutes.signUpPath, AppRoutes.contactPath),
      );
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();

      expect(top(), AppRoutes.contactPath);
      expect(find.byType(ContactNeedsAccountCard), findsOneWidget);
      expect(textOf(tester, _en.contactMessageLabel), 'Hello there');
    });
  });

  group('over the real API stack (scripted server, no real network)', () {
    late AuthApiHarness api;
    late MockAuthRepository repository;

    setUp(() {
      api = AuthApiHarness();
      addTearDown(api.dispose);
      repository = quietAuthRepository();
      // The error interceptor's expiry is the session bloc's expiry, as in
      // the app.
      when(
        () => repository.sessionExpired,
      ).thenAnswer((_) => api.sessionExpired.stream);
      sl.registerFactory<ContactCubit>(
        () => ContactCubit(
          getStudent: fake.getStudent,
          sendMessage: SendContactMessageUseCase(
            ContactRepositoryImpl(
              remote: ContactRemoteDataSource(api.client),
              storage: api.secureStorage,
              logger: MockAppLogger(),
            ),
          ),
          loadCountries: fake.countries,
          getConnectivity: fake.connectivity,
          draftStore: fake.draftStore,
        ),
      );
    });

    testWidgets("a guest's 401 (contact_no_session_401) is CT.9, never "
        'the session-expired flow: still a guest on /contact, no Sign in '
        'opened, no expiry note; signing in then sends for real '
        '(contact_success_200)', (tester) async {
      api.adapter.enqueue(contactResponse('contact_no_session_401'));
      await pumpApp(tester, const AuthState.guest(), repository: repository);
      unawaited(router.push(AppRoutes.contactPath));
      await tester.pumpAndSettle();
      await fillIn(tester);

      await tapSend(tester);

      expect(authBloc.state, isA<Guest>());
      expect(api.sessionExpired.isExpired, isFalse);
      expect(top(), AppRoutes.contactPath);
      expect(find.byType(ContactNeedsAccountCard), findsOneWidget);
      expect(find.text(_en.contactNeedsAccountBanner), findsOneWidget);
      expect(
        find.textContaining(_en.signInExpiredBannerTitle, findRichText: true),
        findsNothing,
      );
      expect(find.byType(SignInPage), findsNothing);
      expect(
        api.adapter.requests.single.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('authorization')),
      );

      // Sign in from CT.9, then send again with the session's token.
      await tapText(tester, _en.guestPromptSignIn);
      expect(find.byType(SignInPage), findsOneWidget);
      when(api.secureStorage.readToken).thenAnswer((_) async => 'jwt');
      fake.student = contactStudent;
      api.adapter.enqueue(contactResponse('contact_success_200'));
      authBloc.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();

      expect(top(), AppRoutes.contactPath);
      expect(textOf(tester, _en.contactMessageLabel), 'Hello there');
      await tapSend(tester);

      expect(find.text(_en.contactSentTitle), findsOneWidget);
      expect(api.adapter.requests.last.headers['Authorization'], 'Bearer jwt');
    });

    testWidgets("a signed-in student's 401 is the session-expired flow "
        '(Sign in with the expiry note), not CT.9', (tester) async {
      when(api.secureStorage.readToken).thenAnswer((_) async => 'jwt');
      fake.student = contactStudent;
      api.adapter.enqueue(contactResponse('contact_no_session_401'));
      await pumpApp(
        tester,
        const AuthState.authenticated(student: sampleStudent),
        repository: repository,
      );
      unawaited(router.push(AppRoutes.contactPath));
      await tester.pumpAndSettle();
      await tester.enterText(input(_en.contactMessageLabel), 'Hello there');
      await tester.pump();

      await tapSend(tester);

      expect(authBloc.state, isA<Unauthenticated>());
      expect(find.byType(ContactNeedsAccountCard), findsNothing);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        find.textContaining(_en.signInExpiredBannerTitle, findRichText: true),
        findsOneWidget,
      );
    });
  });
}
