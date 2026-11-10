import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_action.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';

void main() {
  late MockStartSelectionUseCase start;
  late ApplyStarterCubit starter;
  late GoRouter router;
  late Programme programme;

  setUpAll(() => registerFallbackValue(ApplySamples.programme()));

  setUp(() {
    start = MockStartSelectionUseCase();
    starter = ApplyStarterCubit(start);
    addTearDown(starter.close);
    programme = ApplySamples.programme();
  });

  /// A stand-in P.1 whose Apply runs [startApplying], and a stand-in AP.3.
  Future<void> pumpProgramme(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: AppRoutes.programmeLocation(1),
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: (_, _) => const Text('Explore'),
          routes: [
            GoRoute(
              path: 'programme/:id',
              builder: (_, _) => BlocProvider<ApplyStarterCubit>.value(
                value: starter,
                child: Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () =>
                          unawaited(startApplying(context, programme)),
                      child: const Text('Apply'),
                    ),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: 'pick-universities',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('AP.3 Done'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router);
  }

  for (final outcome in [
    StartOutcome.started,
    StartOutcome.added,
    StartOutcome.alreadyIn,
    StartOutcome.limitReached,
  ]) {
    testWidgets('${outcome.name}: Pick universities opens', (tester) async {
      when(() => start(any())).thenAnswer((_) async => outcome);
      await pumpProgramme(tester);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      verify(() => start(programme)).called(1);
      expect(find.text('AP.3 Done'), findsOneWidget);
    });
  }

  testWidgets('another programme selected: nothing opens yet (AP.2 comes '
      'with US3)', (tester) async {
    when(
      () => start(any()),
    ).thenAnswer((_) async => StartOutcome.differentProgramme);
    await pumpProgramme(tester);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('AP.3 Done'), findsNothing);
    expect(starter.state, isFalse);
  });

  testWidgets('a double tap starts once and opens one screen; once it '
      'closes, Apply works again', (tester) async {
    final done = Completer<StartOutcome>();
    when(() => start(any())).thenAnswer((_) => done.future);
    await pumpProgramme(tester);
    await tester.tap(find.text('Apply'));
    await tester.tap(find.text('Apply'));
    done.complete(StartOutcome.started);
    await tester.pumpAndSettle();
    verify(() => start(any())).called(1);
    expect(find.text('AP.3 Done'), findsOneWidget);
    expect(starter.state, isTrue);

    // A tap that reaches P.1 while AP.3 is open does nothing either.
    await startApplying(
      tester.element(find.text('Apply', skipOffstage: false)),
      programme,
    );
    await tester.pumpAndSettle();
    verifyNever(() => start(any()));

    await tester.tap(find.text('AP.3 Done'));
    await tester.pumpAndSettle();
    expect(starter.state, isFalse);
    expect(find.text('Apply'), findsOneWidget);

    when(() => start(any())).thenAnswer((_) async => StartOutcome.alreadyIn);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('AP.3 Done'), findsOneWidget);
    // One pop leaves P.1: only one AP.3 was ever stacked.
    await tester.tap(find.text('AP.3 Done'));
    await tester.pumpAndSettle();
    expect(find.text('Apply'), findsOneWidget);
  });
}
