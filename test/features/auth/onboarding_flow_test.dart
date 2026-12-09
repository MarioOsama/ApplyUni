import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/session_at_launch.dart';
import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/how_it_works_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'auth_api_harness.dart';
import 'auth_app_harness.dart';
import 'auth_fixtures.dart';

/// Welcome and How it works on a first launch, end to end (US7, T070): the
/// real router, guard, onboarding status, pages, use cases, repositories
/// and preferences, over an in-memory key store and a scripted server.
void main() {
  final en = AppLocalizationsEn();
  late AuthApiHarness api;

  setUp(() async {
    api = AuthApiHarness();
    // Fresh preferences: a new install.
    await registerAuthApp(api);
    // The real service, so a launch reads an empty store as no session.
    FlutterSecureStorage.setMockInitialValues({});
    await sl.unregister<SecureStorageService>();
    sl.registerLazySingleton<SecureStorageService>(
      () => SecureStorageServiceImpl(storage: const FlutterSecureStorage()),
    );
  });

  /// Boots the app the way bootstrap does, from what a launch finds. The
  /// run before it, if any, is closed first, as when the app is killed.
  Future<GoRouter> launch(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    final found = (await sl<RestoreSessionUseCase>()(
      const NoParams(),
    )).getOrElse((_) => fail('no launch'));
    final session = SessionAtLaunch.from(found);
    return bootAuthApp(
      tester,
      initial: session.authState,
      onboardingSeen: session.onboardingSeen,
    );
  }

  /// The screen on top, pushed ones included.
  String top(GoRouter router) => router.routerDelegate.state.uri.toString();

  Future<void> tapButton(WidgetTester tester, String label) async {
    final button = find.widgetWithText(AppButton, label);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  /// A text link, such as Welcome's "Sign in" (A.1), not a button.
  Future<void> tapLink(WidgetTester tester, String label) async {
    final link = find.text(label);
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
  }

  Future<void> tapBack(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(en.actionBack));
    await tester.pumpAndSettle();
  }

  Future<bool> onboardingStored() =>
      sl<PreferencesService>().isOnboardingSeen();

  /// Sign in as the first screen: no back, the language pill (FR-033).
  void expectSignInAsRoot(GoRouter router) {
    expect(routerLocation(router), AppRoutes.signInPath);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(WelcomePage), findsNothing);
    expect(router.canPop(), isFalse);
    expect(find.byType(AppLanguagePill), findsOneWidget);
  }

  testWidgets('a first launch: Welcome (1 of 3) → How it works (2 / 3) → '
      'Create account (3 / 3), back one step at a time; the next launch '
      'opens Sign in (US7 #1, #3, #5)', (tester) async {
    var router = await launch(tester);

    expect(routerLocation(router), AppRoutes.welcomePath);
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(find.bySemanticsLabel(en.stepOfTotal(1, 3)), findsOneWidget);
    expect(router.canPop(), isFalse);

    await tapButton(tester, en.welcomeStart);
    expect(top(router), AppRoutes.howItWorksPath);
    expect(find.byType(HowItWorksPage), findsOneWidget);
    expect(find.text(en.stepCounterLtr(2, 3)), findsOneWidget);
    // Not yet: a student who quits here sees Welcome again.
    expect(await onboardingStored(), isFalse);

    await tapButton(tester, en.howItWorksContinue);
    expect(top(router), '${AppRoutes.signUpPath}?${AppRoutes.stepQuery}=3');
    expect(find.byType(SignUpPage), findsOneWidget);
    expect(find.text(en.stepCounterLtr(3, 3)), findsOneWidget);
    expect(await onboardingStored(), isTrue);

    await tapBack(tester);
    expect(top(router), AppRoutes.howItWorksPath);
    expect(find.byType(HowItWorksPage), findsOneWidget);
    await tapBack(tester);
    expect(top(router), AppRoutes.welcomePath);
    expect(router.canPop(), isFalse);

    router = await launch(tester);
    expectSignInAsRoot(router);
  });

  testWidgets('"I already have an account" pushes Sign in with a back '
      'control and no pill; back returns to Welcome (US7 #4)', (tester) async {
    var router = await launch(tester);

    await tapLink(tester, en.signUpSignInLink);
    expect(top(router), AppRoutes.signInPath);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(router.canPop(), isTrue);
    expect(find.byType(AppLanguagePill), findsNothing);
    expect(await onboardingStored(), isTrue);

    await tapBack(tester);
    expect(top(router), AppRoutes.welcomePath);
    expect(find.byType(WelcomePage), findsOneWidget);

    router = await launch(tester);
    expectSignInAsRoot(router);
  });

  testWidgets('quitting on How it works and relaunching opens Welcome '
      'again (plan assumption)', (tester) async {
    var router = await launch(tester);
    await tapButton(tester, en.welcomeStart);
    expect(find.byType(HowItWorksPage), findsOneWidget);

    router = await launch(tester);

    expect(routerLocation(router), AppRoutes.welcomePath);
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(await onboardingStored(), isFalse);
  });

  testWidgets('a link straight to How it works: back leads to Welcome, '
      'with nothing below it to pop', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        AppRoutes.howItWorksPath;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    final router = await launch(tester);
    expect(find.byType(HowItWorksPage), findsOneWidget);
    expect(router.canPop(), isFalse);

    await tapBack(tester);

    expect(routerLocation(router), AppRoutes.welcomePath);
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('a deep link to an account-only screen on a first launch '
      'opens Sign in, not Welcome (rule 11, FR-027)', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/applications/42';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );

    final router = await launch(tester);

    expect(routerLocation(router), startsWith(AppRoutes.signInPath));
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(WelcomePage), findsNothing);
    // Reaching Sign in ends onboarding, whatever led there (FR-033).
    expect(await onboardingStored(), isTrue);
  });

  testWidgets('signed in from Welcome, then signed out in the same run: '
      'Sign in opens, not Welcome', (tester) async {
    api.adapter
      ..onPath(ApiEndpoints.authLogin, authFakeResponse('login_success_200'))
      ..onPath(
        ApiEndpoints.authLogout,
        authFakeResponse('logout_with_token_302'),
      );
    final router = await launch(tester);
    await tapLink(tester, en.signUpSignInLink);
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'secret-pass');
    await tapButton(tester, en.signInButton);
    expect(routerLocation(router), AppRoutes.explorePath);

    router.go(AppTab.profile.path);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(isolate(en.profileSignOut)));
    await tester.tap(find.text(isolate(en.profileSignOut)));
    await tester.pumpAndSettle();
    await tapButton(tester, en.signOutConfirm);

    expectSignInAsRoot(router);
  });
}
