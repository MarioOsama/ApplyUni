// Explore's pre-prompt slot (spec 008 US4, T050): who gets it, and when the
// sheet opens, over a real router.
import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/catalogue_slot_builders.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_pre_prompt_shown_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/should_show_pre_prompt_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/pre_prompt_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_pre_prompt_host.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/pre_prompt_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_samples.dart';
import '../../helpers/pump_app.dart';

class _MockShouldShow extends Mock implements ShouldShowPrePromptUseCase {}

class _MockMarkShown extends Mock implements MarkPrePromptShownUseCase {}

class _MockTurnOn extends Mock implements TurnOnNotificationsUseCase {}

const _other = '/other';
const _over = '/over';

void main() {
  late _MockShouldShow shouldShow;
  late _MockMarkShown markShown;
  late int made;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(const ShouldShowPrePromptParams(signedIn: true));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    shouldShow = _MockShouldShow();
    markShown = _MockMarkShown();
    made = 0;
    when(() => shouldShow(any())).thenAnswer((_) async => const Right(true));
    when(() => markShown(any())).thenAnswer((_) async => const Right(unit));
    sl.registerFactory<PrePromptCubit>(() {
      made++;
      return PrePromptCubit(
        shouldShow: shouldShow,
        markShown: markShown,
        turnOn: _MockTurnOn(),
      );
    });
  });

  tearDown(sl.reset);

  // Explore with the slot, as the catalogue routes build it, and two more
  // screens to leave it for.
  Future<void> pumpApp(
    WidgetTester tester, {
    required AuthState auth,
    String initial = AppRoutes.explorePath,
  }) async {
    router = GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: (_, _) => CatalogueSlotBuilders.wrapExplore(
            Builder(
              builder: (context) => Stack(
                children: [
                  const Text('explore'),
                  ?CatalogueSlots.explorePromptsOf(context),
                ],
              ),
            ),
          ),
        ),
        GoRoute(path: _other, builder: (_, _) => const Text('other')),
        GoRoute(path: _over, builder: (_, _) => const Text('over')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router, authState: auth);
  }

  Finder sheet() => find.byType(PrePromptSheet);

  AuthBloc authOf(WidgetTester tester) =>
      BlocProvider.of<AuthBloc>(tester.element(find.byType(MaterialApp)));

  testWidgets('wrapExplore fills the slot with notificationsPrePrompt', (
    tester,
  ) async {
    CatalogueSlots? seen;
    await tester.pumpWidget(
      CatalogueSlotBuilders.wrapExplore(
        Builder(
          builder: (context) {
            seen = CatalogueSlots.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(seen?.explorePrompts, same(notificationsPrePrompt));
  });

  for (final auth in [
    const AuthState.guest(),
    const AuthState.unauthenticated(),
  ]) {
    testWidgets('${auth.runtimeType}: nothing is built, no cubit is made, '
        'the phone is not asked, no sheet (FR-017)', (tester) async {
      await pumpApp(tester, auth: auth);

      expect(find.byType(NotificationsPrePromptHost), findsNothing);
      expect(sheet(), findsNothing);
      expect(made, 0);
      verifyNever(() => shouldShow(any()));
    });
  }

  testWidgets('a signed-in student on Explore, the sheet due: it opens, '
      'once', (tester) async {
    await pumpApp(
      tester,
      auth: const AuthState.authenticated(student: sampleStudent),
    );

    expect(sheet(), findsOneWidget);
    expect(made, 1);
    verify(() => markShown(any())).called(1);
  });

  testWidgets('not due (the flag set, or granted): no sheet', (tester) async {
    when(() => shouldShow(any())).thenAnswer((_) async => const Right(false));

    await pumpApp(
      tester,
      auth: const AuthState.authenticated(student: sampleStudent),
    );

    expect(find.byType(NotificationsPrePromptHost), findsOneWidget);
    expect(sheet(), findsNothing);
  });

  testWidgets('a guest signs in over Explore on another screen: the sheet '
      'waits, then opens at Explore (US4-2a)', (tester) async {
    await pumpApp(tester, auth: const AuthState.guest());
    unawaited(router.push(_over));
    await tester.pumpAndSettle();
    expect(find.text('over'), findsOneWidget);

    // Signed in on the form, with Explore alive underneath.
    authOf(tester).add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();
    // Explore is kept under the form, offstage.
    expect(
      find.byType(NotificationsPrePromptHost, skipOffstage: false),
      findsOneWidget,
    );
    expect(sheet(), findsNothing);
    verifyNever(() => shouldShow(any()));

    // The form closes: Explore is on top again.
    router.pop();
    await tester.pumpAndSettle();

    expect(find.text('explore'), findsOneWidget);
    expect(sheet(), findsOneWidget);
    verify(() => markShown(any())).called(1);
  });

  testWidgets('a screen pushed over Explore is not Explore: the delegate '
      'still says Explore, the top location says no', (tester) async {
    await pumpApp(tester, auth: const AuthState.guest());
    unawaited(router.push(_over));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.explorePath,
    );

    authOf(tester).add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();

    expect(sheet(), findsNothing);
  });

  testWidgets('signing out removes the host and its cubit', (tester) async {
    await pumpApp(
      tester,
      auth: const AuthState.authenticated(student: sampleStudent),
    );
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPrePromptHost), findsOneWidget);

    authOf(tester).add(const AuthEvent.signOutRequested());
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsPrePromptHost), findsNothing);
  });
}
