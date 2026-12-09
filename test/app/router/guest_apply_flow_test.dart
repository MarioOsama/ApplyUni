// A guest builds a selection, then signs in to apply (spec 006 US6, T058),
// on the app's real router with the real auth pages over stub use cases.
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/apply_form_page.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/apply/apply_samples.dart';
import '../../features/auth/auth_samples.dart';
import '../../helpers/apply_flow_harness.dart';
import '../../helpers/mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

class _MockSocialSignInUseCase extends Mock implements SocialSignInUseCase {}

void main() {
  late ApplyFlowHarness app;

  setUp(() {
    app = ApplyFlowHarness()..setUp();
  });

  tearDown(sl.reset);

  /// A guest on Explore with three universities picked, who opens the
  /// selection sheet and taps Continue.
  Future<void> continueAsGuest(WidgetTester tester) async {
    app.startSelection();
    await app.pump(tester);
    expect(find.byType(ExplorePage), findsOneWidget);
    await tester.tap(find.byType(SelectionBar));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(AppButton, _en.applyContinue(3)),
    );
    await tester.pumpAndSettle();
  }

  Finder promptButton(String label) => find.widgetWithText(AppButton, label);

  void expectPrompt() {
    expect(find.text(_en.applyPromptTitle), findsOneWidget);
    expect(
      find.text(
        _en.applySignInMessage(ltr(ApplySamples.programme().name)),
      ),
      findsOneWidget,
    );
    for (final label in [
      _en.guestPromptSignIn,
      _en.accountPromptCreateAccount,
      _en.accountPromptStay,
    ]) {
      expect(promptButton(label), findsOneWidget);
    }
  }

  void expectFormWithSelection() {
    expect(app.location, AppRoutes.applyFormPath);
    expect(find.byType(ApplyFormPage), findsOneWidget);
    expect(find.text(_en.applySendingTo(3)), findsOneWidget);
    expect(app.repository.current?.count, 3);
  }

  testWidgets('Continue asks a guest to sign in (G.3): the title, the '
      'programme and the three choices; nothing opens yet', (tester) async {
    await continueAsGuest(tester);

    expectPrompt();
    expect(find.byType(ApplyFormPage), findsNothing);
    expect(app.location, AppRoutes.explorePath);
  });

  testWidgets('Sign in → the form with the same three universities, '
      'filled from the account', (tester) async {
    await continueAsGuest(tester);
    await tester.tap(promptButton(_en.guestPromptSignIn));
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(
      app.location,
      AppRoutes.withFrom(AppRoutes.signInPath, AppRoutes.applyFormPath),
    );

    app.authBloc.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();

    expect(find.byType(SignInPage), findsNothing);
    expectFormWithSelection();
    expect(app.prefill?.ownerUserId, sampleSession.userId);
    expect(app.prefill?.fullName, 'Test Student');
    expect(app.prefill?.phoneDigits, '1000000000');
    expect(find.text('Test Student'), findsOneWidget);
  });

  for (final (label, buttonLabel) in [
    ('Sign in', _en.socialContinueWith('Google')),
    ('Create account', _en.socialSignUpWith('Google')),
  ]) {
    testWidgets('$label → Google → the form with the same three '
        'universities, filled from the account (spec 009 FR-006)', (
      tester,
    ) async {
      registerFallbackValue(
        const SocialSignInParams(provider: SocialProvider.google),
      );
      final useCase = _MockSocialSignInUseCase();
      when(() => useCase.available).thenReturn(const [SocialProvider.google]);
      when(
        () => useCase(any()),
      ).thenAnswer((_) async => ProviderSignedIn(sampleSession));
      final connectivity = MockGetConnectivityStatusUseCase();
      when(
        () => connectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
      // A real cubit and page over the stubbed use case; the harness's
      // teardown removes the registration.
      sl
        ..unregister<SocialSignInCubit>()
        ..registerFactory<SocialSignInCubit>(
          () =>
              SocialSignInCubit(signIn: useCase, getConnectivity: connectivity),
        );
      await continueAsGuest(tester);
      await tester.tap(
        promptButton(
          label == 'Sign in'
              ? _en.guestPromptSignIn
              : _en.accountPromptCreateAccount,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(buttonLabel));
      await tester.tap(find.text(buttonLabel));
      await tester.pumpAndSettle();

      // The guest's `from` went along with the sign-in.
      verify(
        () => useCase(
          const SocialSignInParams(
            provider: SocialProvider.google,
            returnTo: AppRoutes.applyFormPath,
          ),
        ),
      ).called(1);
      expect(find.byType(SignInPage), findsNothing);
      expect(find.byType(SignUpPage), findsNothing);
      expect(find.byType(AccountCreatedPage), findsNothing);
      expectFormWithSelection();
      expect(find.text('Test Student'), findsOneWidget);
    });
  }

  testWidgets('Create an account → Account created → Continue opens the '
      'form with the selection', (tester) async {
    await continueAsGuest(tester);
    await tester.tap(promptButton(_en.accountPromptCreateAccount));
    await tester.pumpAndSettle();
    expect(find.byType(SignUpPage), findsOneWidget);
    expect(
      app.location,
      AppRoutes.withFrom(AppRoutes.signUpPath, AppRoutes.applyFormPath),
    );

    app.authBloc.add(AuthEvent.accountCreated(sampleSession));
    await tester.pumpAndSettle();
    expect(find.byType(AccountCreatedPage), findsOneWidget);

    await tester.tap(find.text(_en.accountCreatedStart));
    await tester.pumpAndSettle();

    expect(find.byType(AccountCreatedPage), findsNothing);
    expectFormWithSelection();
    expect(find.text('Test Student'), findsOneWidget);
  });

  testWidgets('"Stay as a guest" keeps the guest on Explore with the '
      'selection', (tester) async {
    await continueAsGuest(tester);
    await tester.tap(promptButton(_en.accountPromptStay));
    await tester.pumpAndSettle();

    expect(find.text(_en.applyPromptTitle), findsNothing);
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(find.byType(SelectionBar), findsOneWidget);
    expect(app.location, AppRoutes.explorePath);
    expect(app.authBloc.state, isA<Guest>());
    expect(app.repository.current?.count, 3);
  });

  for (final (label, screen) in [
    (_en.guestPromptSignIn, SignInPage),
    (_en.accountPromptCreateAccount, SignUpPage),
  ]) {
    testWidgets('back from $screen keeps the guest on Explore with the '
        'selection', (tester) async {
      await continueAsGuest(tester);
      await tester.tap(promptButton(label));
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();

      expect(find.byType(screen), findsNothing);
      expect(find.byType(ExplorePage), findsOneWidget);
      expect(find.byType(SelectionBar), findsOneWidget);
      expect(app.location, AppRoutes.explorePath);
      expect(app.authBloc.state, isA<Guest>());
      expect(app.repository.current?.count, 3);
    });
  }

  testWidgets('after "Stay as a guest", Continue asks again', (tester) async {
    await continueAsGuest(tester);
    await tester.tap(promptButton(_en.accountPromptStay));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SelectionBar));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, _en.applyContinue(3)));
    await tester.pumpAndSettle();
    expectPrompt();
  });
}
