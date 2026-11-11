import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/switch_preview.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/preview_switch_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/switch_programme_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_action.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/switch_programme_sheet.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../catalogue/catalogue_mocks.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// "Diploma in Business Admin" at university 1.
final Programme _business = ApplySamples.programme(
  id: 301,
  name: 'Diploma in Business Admin',
);

/// Accounting at 1, 2 and 3 → Business Admin, kept at 1 only.
final SwitchPreview _preview = SwitchPreview(
  newSubject: _business,
  kept: [ApplySamples.offering(1, programme: _business)],
  removed: [ApplySamples.offering(2), ApplySamples.offering(3)],
);

void main() {
  late MockStartSelectionUseCase start;
  late MockPreviewSwitchUseCase previewSwitch;
  late MockSwitchProgrammeUseCase switchProgramme;
  late MockWatchSelectionUseCase watchSelection;
  late ApplyStarterCubit starter;
  late GoRouter router;
  late Programme programme;

  setUpAll(() {
    registerFallbackValue(ApplySamples.programme());
    registerFallbackValue(_preview);
    registerFallbackValue(
      FindOfferingsParams(subject: _business, startUniversityId: 1),
    );
  });

  setUp(() {
    start = MockStartSelectionUseCase();
    previewSwitch = MockPreviewSwitchUseCase();
    switchProgramme = MockSwitchProgrammeUseCase();
    watchSelection = MockWatchSelectionUseCase();
    starter = ApplyStarterCubit(
      startSelection: start,
      previewSwitch: previewSwitch,
      switchProgramme: switchProgramme,
      watchSelection: watchSelection,
    );
    addTearDown(starter.close);
    programme = ApplySamples.programme();
    when(
      () => watchSelection.current,
    ).thenReturn(ApplySamples.selection([1, 2, 3]));
    when(() => switchProgramme(any())).thenReturn(2);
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

  group('another programme selected (US3)', () {
    final keep = _en.applySwitchKeep(ltr('Diploma in Accounting'));

    setUp(() {
      programme = _business;
      when(
        () => start(any()),
      ).thenAnswer((_) async => StartOutcome.differentProgramme);
      when(
        () => previewSwitch(any()),
      ).thenAnswer((_) async => Right(_preview));
    });

    Future<void> tapApply(WidgetTester tester) async {
      await pumpProgramme(tester);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
    }

    testWidgets('AP.2 opens for the new programme, kept and removed '
        '(US3 #1)', (tester) async {
      await tapApply(tester);
      verify(() => previewSwitch(_business)).called(1);
      expect(find.byType(SwitchProgrammeRows), findsOneWidget);
      expect(
        find.text(_en.applySwitchTitle(ltr('Diploma in Business Admin'))),
        findsOneWidget,
      );
      expect(find.text(_en.applySwitchKept), findsOneWidget);
      expect(find.text(_en.applySwitchRemovedTag), findsNWidgets(2));
      expect(starter.state, isTrue, reason: 'busy while AP.2 is open');
    });

    testWidgets('Switch: the switch is made, Pick universities opens and '
        '"2 universities were removed" shows over it (US3 #2)', (
      tester,
    ) async {
      await tapApply(tester);
      await tester.tap(find.widgetWithText(AppButton, _en.applySwitchConfirm));
      await tester.pumpAndSettle();
      verify(() => switchProgramme(_preview)).called(1);
      expect(find.text('AP.3 Done'), findsOneWidget);
      expect(find.text(_en.applySwitchedNotice(2)), findsOneWidget);
      expect(starter.state, isTrue, reason: 'busy until AP.3 closes');

      await tester.tap(find.text('AP.3 Done'));
      await tester.pumpAndSettle();
      expect(starter.state, isFalse);
    });

    testWidgets('Keep: nothing changes and nothing opens (US3 #3)', (
      tester,
    ) async {
      await tapApply(tester);
      await tester.tap(find.widgetWithText(AppButton, keep));
      await tester.pumpAndSettle();
      verifyNever(() => switchProgramme(any()));
      expect(find.text('AP.3 Done'), findsNothing);
      expect(find.byType(SwitchProgrammeRows), findsNothing);
      expect(starter.state, isFalse);
    });

    testWidgets('a dismissal: nothing changes (US3 #3)', (tester) async {
      await tapApply(tester);
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      verifyNever(() => switchProgramme(any()));
      expect(find.text('AP.3 Done'), findsNothing);
      expect(starter.state, isFalse);
    });

    testWidgets('offline: "needs a connection", no sheet, nothing changes', (
      tester,
    ) async {
      when(
        () => previewSwitch(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      await tapApply(tester);
      expect(find.text(_en.applyOfferingsOfflineBody), findsOneWidget);
      expect(find.byType(SwitchProgrammeRows), findsNothing);
      verifyNever(() => switchProgramme(any()));
      expect(starter.state, isFalse);
    });

    testWidgets('another failure: "We couldn’t load the universities…"', (
      tester,
    ) async {
      when(() => previewSwitch(any())).thenAnswer(
        (_) async => const Left(ServerFailure(statusCode: 500)),
      );
      await tapApply(tester);
      expect(find.text(_en.applyOfferingsErrorBody), findsOneWidget);
      expect(find.byType(SwitchProgrammeRows), findsNothing);
    });

    testWidgets('nothing to switch from any more: nothing opens', (
      tester,
    ) async {
      when(
        () => previewSwitch(any()),
      ).thenAnswer((_) async => const Right(null));
      await tapApply(tester);
      expect(find.byType(SwitchProgrammeRows), findsNothing);
      expect(find.text('AP.3 Done'), findsNothing);
      expect(starter.state, isFalse);
    });

    testWidgets('a double tap opens one AP.2', (tester) async {
      final found = Completer<Either<Failure, SwitchPreview?>>();
      when(() => previewSwitch(any())).thenAnswer((_) => found.future);
      await pumpProgramme(tester);
      await tester.tap(find.text('Apply'));
      await tester.pump();
      await tester.tap(find.text('Apply'));
      found.complete(Right(_preview));
      await tester.pumpAndSettle();
      verify(() => start(any())).called(1);
      verify(() => previewSwitch(any())).called(1);
      expect(find.byType(SwitchProgrammeRows), findsOneWidget);
    });
  });

  testWidgets('US3 independent test, with the real selection: Accounting at '
      'APU, MAHSA and MSU; Apply on Business Admin at APU → AP.2 (APU kept, '
      '2 removed) → Switch: Business Admin at APU alone, "2 removed"', (
    tester,
  ) async {
    final repository = SelectionRepositoryImpl(SelectionStore())
      ..start(ApplySamples.selection([1, 2, 3]));
    final catalogue = MockCatalogueRepository();
    final findOfferings = MockFindOfferingsUseCase();
    when(() => findOfferings(any())).thenAnswer(
      (_) async => Right([ApplySamples.offering(1, programme: _business)]),
    );
    starter = ApplyStarterCubit(
      startSelection: StartSelectionUseCase(repository, catalogue),
      previewSwitch: PreviewSwitchUseCase(repository, findOfferings),
      switchProgramme: SwitchProgrammeUseCase(repository),
      watchSelection: WatchSelectionUseCase(repository),
    );
    addTearDown(starter.close);
    programme = _business;

    await pumpProgramme(tester);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text(_en.applySwitchKept), findsOneWidget);
    expect(find.text(_en.applySwitchRemovedTag), findsNWidgets(2));

    await tester.tap(find.widgetWithText(AppButton, _en.applySwitchConfirm));
    await tester.pumpAndSettle();
    final now = repository.current!;
    expect(now.subject, _business);
    expect(now.count, 1);
    expect(now.universities.single.universityId, 1);
    expect(find.text(_en.applySwitchedNotice(2)), findsOneWidget);
    expect(find.text('AP.3 Done'), findsOneWidget);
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
