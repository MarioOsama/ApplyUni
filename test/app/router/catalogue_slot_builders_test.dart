import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/catalogue_slot_builders.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_action.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/in_application_card.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_unread_count_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/unread_badge_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/apply/apply_mocks.dart';
import '../../features/apply/apply_samples.dart';
import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../helpers/no_compare.dart';
import '../../helpers/pump_app.dart';

class _MockNotificationsRepository extends Mock
    implements NotificationsRepository {}

void main() {
  late ApplyStarterCubit starter;
  late SelectionRepositoryImpl selection;

  setUp(() {
    starter = ApplyStarterCubit(
      startSelection: MockStartSelectionUseCase(),
      previewSwitch: MockPreviewSwitchUseCase(),
      switchProgramme: MockSwitchProgrammeUseCase(),
      watchSelection: MockWatchSelectionUseCase(),
    );
    selection = SelectionRepositoryImpl(SelectionStore());
    final labels = MockGetProgrammeLabelsUseCase();
    when(labels.call).thenAnswer((_) async => ProgrammeLabels.none);
    registerNoCompare();
    sl
      ..registerFactory<ApplyStarterCubit>(() => starter)
      ..registerFactory<SelectionCubit>(
        () => SelectionCubit(
          watchSelection: WatchSelectionUseCase(selection),
          removeUniversity: RemoveUniversityUseCase(selection),
          clearSelection: ClearSelectionUseCase(selection),
          getLabels: labels,
        ),
      );
  });

  tearDown(sl.reset);

  Future<CatalogueSlots?> pumpSlots(WidgetTester tester) async {
    CatalogueSlots? seen;
    await tester.pumpWidget(
      CatalogueSlotBuilders.wrap(
        Builder(
          builder: (context) {
            seen = CatalogueSlots.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return seen;
  }

  testWidgets("P.1's Apply is startApplying (US1); the bottom overlay is the "
      "selection bar and U.7's card the application card (US2); the heart and "
      'its pending save fill their slots (US7); the compare button fills '
      "P.1's hero slot (US8)", (tester) async {
    selection.start(ApplySamples.selection());
    final slots = await pumpSlots(tester);
    expect(slots, isNotNull);
    expect(slots?.onApply, same(startApplying));
    expect(slots?.bottomOverlay, same(selectionBar));
    expect(slots?.universityCard, same(inApplicationCard));
    expect(slots?.programmeHeroAction, same(compareButton));
    expect(slots?.programmeBarLeading, same(programmeHeart));
    expect(slots?.onProgrammeOpened, same(savePendingProgramme));
  });

  testWidgets('the starter cubit is provided above the page, made only when '
      'Apply reads it', (tester) async {
    late BuildContext page;
    var made = 0;
    sl
      ..unregister<ApplyStarterCubit>()
      ..registerFactory<ApplyStarterCubit>(() {
        made++;
        return starter;
      });
    await tester.pumpWidget(
      CatalogueSlotBuilders.wrap(
        Builder(
          builder: (context) {
            page = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(made, 0);
    expect(page.read<ApplyStarterCubit>(), same(starter));
    expect(made, 1);
  });

  testWidgets('the compare cubit is provided above the page, made only when '
      'the compare button reads it, and it is the same one for every '
      'reader below', (tester) async {
    late BuildContext page;
    var made = 0;
    await unregisterNoCompare();
    sl.registerFactory<CompareButtonCubit>(() {
      made++;
      return noCompareCubit();
    });
    await tester.pumpWidget(
      CatalogueSlotBuilders.wrap(
        Builder(
          builder: (context) {
            page = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(made, 0);
    final cubit = page.read<CompareButtonCubit>();
    expect(page.read<CompareButtonCubit>(), same(cubit));
    expect(made, 1);
  });

  testWidgets('no selection: no bottom overlay at all', (tester) async {
    final slots = await pumpSlots(tester);
    expect(slots?.bottomOverlay, isNull);
    expect(slots?.universityCard, same(inApplicationCard));
  });

  testWidgets('a rebuild keeps the same slots, so the pages under them '
      "aren't told to rebuild", (tester) async {
    selection.start(ApplySamples.selection());
    final first = await pumpSlots(tester);
    final second = await pumpSlots(tester);
    expect(second?.onApply, same(first?.onApply));
    expect(second?.bottomOverlay, same(first?.bottomOverlay));
    expect(second?.universityCard, same(first?.universityCard));
    expect(second?.programmeHeroAction, same(first?.programmeHeroAction));
    expect(second?.programmeBarLeading, same(first?.programmeBarLeading));
    expect(second?.onProgrammeOpened, same(first?.onProgrammeOpened));
    expect(second?.updateShouldNotify(first!), isFalse);
  });

  testWidgets('the bar and the card read the selection the wrapper '
      'provides: shown for a selection, gone without one', (tester) async {
    selection.start(ApplySamples.selection([1, 2]));
    await tester.pumpApp(
      CatalogueSlotBuilders.wrap(
        Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                inApplicationCard(context, 1),
                inApplicationCard(context, 9),
              ],
            ),
            bottomNavigationBar: CatalogueSlots.bottomOverlayOf(context),
          ),
        ),
      ),
    );
    expect(find.byType(SelectionBar), findsOneWidget);
    expect(find.text(ltr('Diploma in Accounting')), findsNWidgets(2));
    expect(find.byType(InApplicationCard), findsNWidgets(2));

    selection.clear();
    await tester.pumpAndSettle();
    expect(find.text(ltr('Diploma in Accounting')), findsNothing);
  });

  group("a page's bottom inset (Scaffold drops the body's when it has a "
      'bottom bar)', () {
    Future<List<double>> pumpPage(WidgetTester tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPadding);
      final seen = <double>[];
      await tester.pumpApp(
        CatalogueSlotBuilders.wrap(
          Builder(
            builder: (context) => Scaffold(
              body: Builder(
                builder: (context) {
                  seen.add(MediaQuery.paddingOf(context).bottom);
                  return const SizedBox.expand();
                },
              ),
              bottomNavigationBar: CatalogueSlots.bottomOverlayOf(context),
            ),
          ),
        ),
      );
      return seen;
    }

    Scaffold scaffold(WidgetTester tester) =>
        tester.widget<Scaffold>(find.byType(Scaffold).last);

    testWidgets('no selection: no bottom bar, so the body keeps the inset', (
      tester,
    ) async {
      final seen = await pumpPage(tester);
      expect(scaffold(tester).bottomNavigationBar, isNull);
      expect(seen.last, 34);
    });

    testWidgets('a selection brings the bar; clearing it takes it away', (
      tester,
    ) async {
      final seen = await pumpPage(tester);
      selection.start(ApplySamples.selection());
      await tester.pumpAndSettle();
      expect(scaffold(tester).bottomNavigationBar, isA<SelectionBar>());
      expect(find.text(ltr('Diploma in Accounting')), findsOneWidget);

      selection.clear();
      await tester.pumpAndSettle();
      expect(scaffold(tester).bottomNavigationBar, isNull);
      expect(seen.last, 34);
    });
  });

  group("Explore's bell badge (spec 008 US3, T034)", () {
    late _MockNotificationsRepository notifications;
    late NotificationsStore store;
    late int made;
    late AuthBloc auth;

    AppNotification unread(int id) =>
        AppNotification(id: id, title: 't', body: 'b');

    setUp(() {
      notifications = _MockNotificationsRepository();
      store = NotificationsStore(repository: notifications);
      made = 0;
      sl.registerFactory<UnreadBadgeCubit>(() {
        made++;
        return UnreadBadgeCubit(WatchUnreadCountUseCase(store));
      });
    });

    tearDown(() async {
      await auth.close();
      await store.dispose();
    });

    // The header the slot builds, as a string of its count.
    Future<void> pumpExplore(WidgetTester tester, AuthState initial) async {
      auth = testAuthBloc(initial);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: BlocProvider<AuthBloc>.value(
            value: auth,
            child: CatalogueSlotBuilders.wrapExplore(
              Builder(
                builder: (context) => CatalogueSlots.bellBadgeOf(
                  context,
                  (count) => Text('count: $count'),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Future<void> load(WidgetTester tester, List<AppNotification> items) async {
      when(
        () => notifications.load(),
      ).thenAnswer((_) async => Right(items));
      await store.refresh(force: true);
      await tester.pumpAndSettle();
    }

    testWidgets('wrapExplore fills the bell and pre-prompt slots only', (
      tester,
    ) async {
      CatalogueSlots? seen;
      auth = testAuthBloc(const AuthState.guest());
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
      expect(seen?.bellBadge, same(unreadBellBadge));
      expect(seen?.explorePrompts, same(notificationsPrePrompt));
      expect(seen?.onApply, isNull);
      expect(seen?.bottomOverlay, isNull);
      expect(seen?.programmeHeroAction, isNull);
    });

    for (final initial in [
      const AuthState.guest(),
      const AuthState.unauthenticated(),
    ]) {
      testWidgets('${initial.runtimeType}: no count, and no cubit is made', (
        tester,
      ) async {
        await pumpExplore(tester, initial);
        await load(tester, [unread(1)]);

        expect(find.text('count: null'), findsOneWidget);
        expect(made, 0);
      });
    }

    testWidgets('a signed-in student: the header gets the count of the store, '
        'which follows a load, a read mark and a rollback', (tester) async {
      await pumpExplore(
        tester,
        const AuthState.authenticated(student: sampleStudent),
      );
      expect(find.text('count: null'), findsOneWidget);
      expect(made, 1);

      await load(tester, [unread(1), unread(2), unread(3)]);
      expect(find.text('count: 3'), findsOneWidget);

      store.markReadOptimistic(1);
      await tester.pumpAndSettle();
      expect(find.text('count: 2'), findsOneWidget);

      store.rollbackRead(1);
      await tester.pumpAndSettle();
      expect(find.text('count: 3'), findsOneWidget);
      expect(made, 1, reason: 'one cubit for the signed-in session');
    });

    testWidgets('a failed refresh keeps the count', (tester) async {
      await pumpExplore(
        tester,
        const AuthState.authenticated(student: sampleStudent),
      );
      await load(tester, [unread(1), unread(2)]);
      when(
        () => notifications.load(),
      ).thenAnswer((_) async => const Left(Failure.network()));

      await store.refresh(force: true);
      await tester.pumpAndSettle();

      expect(find.text('count: 2'), findsOneWidget);
    });

    testWidgets('signing out drops the badge and the cubit; the next '
        "student's starts from the store", (tester) async {
      await pumpExplore(
        tester,
        const AuthState.authenticated(student: sampleStudent),
      );
      await load(tester, [unread(1)]);
      expect(find.text('count: 1'), findsOneWidget);

      auth.add(const AuthEvent.signOutRequested());
      await tester.pumpAndSettle();
      expect(find.text('count: null'), findsOneWidget);

      // The store was cleared at sign-out (T041), then the next student's
      // list loaded.
      store.clear();
      auth.add(AuthEvent.signedIn(sampleSession));
      await tester.pumpAndSettle();
      expect(find.text('count: null'), findsOneWidget);
      expect(made, 2);

      await load(tester, [unread(7), unread(8)]);
      expect(find.text('count: 2'), findsOneWidget);
    });
  });
}
