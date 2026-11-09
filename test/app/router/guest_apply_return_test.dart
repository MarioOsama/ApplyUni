// A guest applying, then signing in or creating an account, comes straight
// back to that programme's Apply (spec 005 US7, SC-005, T060;
// contracts/catalogue-routing.md §4 cases 1, 2, 3 and 6), on the app's real
// router with the real auth pages over stub use cases.
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/apply_placeholder_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../features/auth/sign_up_test_setup.dart';
import '../../features/catalogue/catalogue_mocks.dart';
import '../../features/catalogue/catalogue_samples.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The programme the guest applies to, at university 7.
const int _programmeId = 42;
const int _universityId = 7;

final String _programme = AppRoutes.programmeLocation(_programmeId);
final String _apply = AppRoutes.applyLocation(_programmeId, _universityId);

void main() {
  late AuthBloc authBloc;
  late GoRouter router;
  late MockProgrammeDetailsCubit programmeCubit;

  setUp(() {
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    // P.1 and P.6 loaded, each route with its own cubit.
    sl.registerFactory<ProgrammeDetailsCubit>(() {
      programmeCubit = MockProgrammeDetailsCubit();
      whenListen(
        programmeCubit,
        const Stream<ProgrammeDetailsState>.empty(),
        initialState: ProgrammeDetailsState(
          status: CatalogueStatus.success,
          programme: CatalogueSamples.programme(
            id: _programmeId,
            universityId: _universityId,
          ),
          university: CatalogueSamples.university(),
          levels: const [CatalogueSamples.diploma],
        ),
      );
      when(() => programmeCubit.load(any())).thenAnswer((_) async {});
      return programmeCubit;
    });
    registerFakeSignIn(sl);
    registerFakeSignUp(sl);
  });

  tearDown(sl.reset);

  /// The app's router as a guest, as after a cold start.
  Future<void> pumpRouter(WidgetTester tester) async {
    authBloc = testAuthBloc(const AuthState.guest());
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

  String uri() => router.routerDelegate.currentConfiguration.uri.toString();

  /// A guest on P.1 taps Apply, then [choice] in G.3.
  Future<void> applyThen(WidgetTester tester, String choice) async {
    router.go(_programme);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, _en.programmeApply));
    await tester.pumpAndSettle();
    expect(find.byType(AppAccountPromptSheet), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, choice));
    await tester.pumpAndSettle();
  }

  /// P.6 for the programme on top, with its P.1 under it.
  Future<void> expectApplyOverProgramme(WidgetTester tester) async {
    expect(uri(), _apply);
    expect(find.byType(ApplyPlaceholderPage), findsOneWidget);
    expect(
      find.byType(ProgrammeDetailsPage, skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(
      find.widgetWithText(AppButton, _en.applyBackToProgramme),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ApplyPlaceholderPage), findsNothing);
    expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
    // go_router built P.1 as P.6's parent, with the Apply location's query.
    expect(Uri.parse(uri()).path, _programme);
    verify(() => programmeCubit.load(_programmeId)).called(greaterThan(0));
  }

  testWidgets('case 1: Apply → Sign in → signed in: P.6 over P.1 for the '
      'same programme', (tester) async {
    await pumpRouter(tester);
    await applyThen(tester, _en.guestPromptSignIn);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(
      router.routerDelegate.state.uri.toString(),
      AppRoutes.withFrom(AppRoutes.signInPath, _apply),
    );

    authBloc.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();

    await expectApplyOverProgramme(tester);
  });

  testWidgets('case 2: Apply → Create an account → Account created (from '
      'kept) → "Start exploring": P.6 over P.1', (tester) async {
    await pumpRouter(tester);
    await applyThen(tester, _en.accountPromptCreateAccount);
    expect(find.byType(SignUpPage), findsOneWidget);

    authBloc.add(AuthEvent.accountCreated(sampleSession));
    await tester.pumpAndSettle();
    expect(find.byType(AccountCreatedPage), findsOneWidget);
    expect(uri(), AppRoutes.withFrom(AppRoutes.accountCreatedPath, _apply));

    await tester.tap(find.widgetWithText(AppButton, _en.accountCreatedStart));
    await tester.pumpAndSettle();

    await expectApplyOverProgramme(tester);
  });

  testWidgets('case 2, through Sign in: its "Create an account" keeps the '
      'Apply return', (tester) async {
    await pumpRouter(tester);
    await applyThen(tester, _en.guestPromptSignIn);
    final createLink = find.textContaining(_en.signInCreateAccountLink);
    await tester.ensureVisible(createLink.first);
    await tester.pumpAndSettle();
    await tester.tap(createLink.first);
    await tester.pumpAndSettle();
    expect(find.byType(SignUpPage), findsOneWidget);
    expect(
      router.routerDelegate.state.uri.toString(),
      AppRoutes.withFrom(AppRoutes.signUpPath, _apply),
    );

    authBloc.add(AuthEvent.accountCreated(sampleSession));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, _en.accountCreatedStart));
    await tester.pumpAndSettle();

    await expectApplyOverProgramme(tester);
  });

  for (final choice in [
    _en.guestPromptSignIn,
    _en.accountPromptCreateAccount,
  ]) {
    testWidgets('case 3: Apply → "$choice" → back: P.1, still a guest, no '
        'P.6', (tester) async {
      await pumpRouter(tester);
      await applyThen(tester, choice);

      await tester.tap(find.bySemanticsLabel(_en.actionBack).first);
      await tester.pumpAndSettle();

      expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
      expect(find.byType(ApplyPlaceholderPage), findsNothing);
      expect(find.byType(AppAccountPromptSheet), findsNothing);
      expect(router.routerDelegate.state.uri.toString(), _programme);
      expect(authBloc.state, const AuthState.guest());
    });
  }

  testWidgets('case 6: a cold start with a guest session opens Explore; the '
      'pending Apply is forgotten', (tester) async {
    await pumpRouter(tester);
    await applyThen(tester, _en.guestPromptSignIn);
    expect(find.byType(SignInPage), findsOneWidget);

    // The app closes, then starts again with the stored guest session.
    // (The first router is disposed by its own tear-down.)
    await tester.pumpWidget(const SizedBox());
    await pumpRouter(tester);

    expect(uri(), AppRoutes.explorePath);
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(find.byType(SignInPage), findsNothing);
    expect(find.byType(ApplyPlaceholderPage), findsNothing);
  });
}
