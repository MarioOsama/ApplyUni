// The Saved tab (F.1, F.3 – F.6; spec 006 US7, T069) against the page test
// standard (tasks.md, PTS), over a real SavedCubit whose use cases are
// mocked and whose shared list the test drives the way the store would.
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failure_message_mapper.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/logo_tile.dart';
import 'package:apply_uni_app/core/widgets/src/nav_action_link.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_compare_bar.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_skeleton.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../catalogue/catalogue_samples.dart';
import '../../saved_mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const Failure _server = Failure.server(statusCode: 500);
const Failure _network = Failure.network();

/// A saved programme; [fee] and [university] as the server sends them.
SavedProgramme _row(
  int id, {
  String? name,
  String university = 'APU',
  String? fee = '5800',
}) => SavedProgramme(
  entryId: 1000 + id,
  programmeId: id,
  savedAt: DateTime.utc(2026, 11, 10, 12),
  name: name ?? 'Diploma $id',
  universityId: id,
  universityName: university,
  fee: fee,
);

/// F.1's three rows.
final List<SavedProgramme> _three = [_row(1), _row(2), _row(3)];

/// The rows of the longest names (PTS 1).
final List<SavedProgramme> _longNames = [
  for (var id = 1; id <= 3; id++)
    _row(
      id,
      name: 'Bachelor of Mechanical Engineering with Honours',
      university: CatalogueSamples.longestUniversityName,
      fee: '12,500 USD',
    ),
];

Finder _rowOf(int id) => find.byKey(ValueKey(id));

Finder _heart(int id) =>
    find.descendant(of: _rowOf(id), matching: find.byType(AppBareIconButton));

Finder _text(String text) => find.text(text);

void main() {
  late MockWatchSavedUseCase watch;
  late MockLoadSavedUseCase load;
  late MockSaveProgrammeUseCase save;
  late MockRemoveSavedProgrammeUseCase remove;
  late StreamController<SavedState> store;
  late SavedState current;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const LoadSavedParams());
    registerFallbackValue(SaveProgrammeParams(_row(99)));
  });

  setUp(() {
    watch = MockWatchSavedUseCase();
    load = MockLoadSavedUseCase();
    save = MockSaveProgrammeUseCase();
    remove = MockRemoveSavedProgrammeUseCase();
    store = StreamController<SavedState>.broadcast(sync: true);
    addTearDown(store.close);
    current = const SavedLoaded([]);
    when(() => watch.current).thenAnswer((_) => current);
    when(() => watch(any())).thenAnswer((_) => store.stream);
    when(() => load(any())).thenAnswer((_) async => const Right([]));
  });

  /// What the store does: the list becomes [rows].
  void setList(List<SavedProgramme> rows, [Set<int> pending = const {}]) {
    current = SavedLoaded(rows, pending);
    store.add(current);
  }

  /// Pumps the tab over stand-ins for Explore and P.1 (they show their
  /// location), in the state [saved] is.
  ///
  /// The page has no bottom bar of its own: F.2's Compare bar is the shell's
  /// (`SavedPickBottom`). So the page sits in a scaffold whose bottom slot
  /// holds the [SavedCompareBar] while picking, as the shell's does; with
  /// [shellBar] false the slot stays empty.
  Future<void> pumpSaved(
    WidgetTester tester, {
    SavedState? saved,
    Future<bool> Function(List<SavedProgramme> picked)? onCompare,
    bool shellBar = true,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    ConnectivityStatus connection = ConnectivityStatus.online,
  }) async {
    if (saved != null) current = saved;
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: connection),
    );
    final cubit = SavedCubit(
      watchSaved: watch,
      loadSaved: load,
      saveProgramme: save,
      removeSavedProgramme: remove,
    );
    addTearDown(cubit.close);
    Widget location(BuildContext _, GoRouterState route) =>
        Scaffold(body: Text('at ${route.uri}'));
    router = GoRouter(
      initialLocation: '/saved',
      routes: [
        GoRoute(
          path: '/saved',
          builder: (_, _) => BlocProvider.value(
            value: cubit,
            child: Scaffold(
              body: const SavedPage(),
              bottomNavigationBar: shellBar
                  ? BlocSelector<SavedCubit, SavedListState, bool>(
                      selector: (state) => state.picking,
                      builder: (context, picking) => picking
                          ? SavedCompareBar(
                              onCompare: onCompare ?? (_) async => true,
                            )
                          : const SizedBox.shrink(),
                    )
                  : null,
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.explorePath,
          builder: location,
          routes: [GoRoute(path: 'programme/:id', builder: location)],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      locale: locale,
      size: size,
      textScale: textScale,
      settle: settle,
      wrap: (app) => BlocProvider<ConnectivityCubit>.value(
        value: connectivity,
        child: app,
      ),
    );
  }

  /// Lets a snackbar come in, and out again once the test is done with it.
  Future<void> showSnack(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> dismissSnack(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      for (final status in SavedListStatus.values) {
        testWidgets('${status.name} in ${locale.languageCode}: no overflow', (
          tester,
        ) async {
          final saved = switch (status) {
            SavedListStatus.loading => const SavedLoading(),
            SavedListStatus.loaded => SavedLoaded(_longNames),
            SavedListStatus.empty => const SavedLoaded([]),
            SavedListStatus.error => const SavedFailed(_server),
            SavedListStatus.offline => const SavedFailed(_network),
          };
          await pumpSaved(
            tester,
            saved: saved,
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
            settle: status != SavedListStatus.loading,
          );
          expectNoOverflow(tester);
        });
      }

      testWidgets('the snackbars with their buttons in ${locale.languageCode}: '
          'no overflow', (tester) async {
        when(() => remove(any())).thenAnswer((_) async {
          setList([_longNames[1], _longNames[2]]);
          return const Right(RemoveOutcome.removed);
        });
        await pumpSaved(
          tester,
          saved: SavedLoaded(_longNames),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        await tester.tap(_heart(1));
        await showSnack(tester);
        expectNoOverflow(tester);
        expect(
          _text(locale.languageCode == 'en' ? _en.savedUndo : _ar.savedUndo),
          findsOneWidget,
        );
        await dismissSnack(tester);
      });
    }
  });

  group('PTS 2: F.4 loading', () {
    testWidgets('the header, then placeholders announced once', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSaved(tester, saved: const SavedLoading(), settle: false);
      expect(_text(_en.savedTitle), findsOneWidget);
      expect(_text(_en.savedSubtitle), findsOneWidget);
      expect(find.byType(SavedSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
      expect(find.byType(AppBareIconButton), findsNothing);
      expect(find.byType(RefreshIndicator), findsNothing);
      semantics.dispose();
    });

    testWidgets('it turns into the list when the list arrives', (
      tester,
    ) async {
      await pumpSaved(tester, saved: const SavedLoading(), settle: false);
      setList(_three);
      await tester.pumpAndSettle();
      expect(find.byType(SavedSkeleton), findsNothing);
      expect(_rowOf(1), findsOneWidget);
    });
  });

  group('PTS 2: F.1 the list', () {
    for (final (locale, l10n) in [
      (const Locale('en'), _en),
      (const Locale('ar'), _ar),
    ]) {
      testWidgets('the title, the count, the rows and the note in '
          '${locale.languageCode}', (tester) async {
        await pumpSaved(
          tester,
          saved: SavedLoaded(_three),
          locale: locale,
        );
        expect(_text(l10n.savedTitle), findsOneWidget);
        expect(_text(l10n.savedCount(3)), findsOneWidget);
        for (final id in [1, 2, 3]) {
          expect(
            find.descendant(
              of: _rowOf(id),
              matching: _text(isolate('Diploma $id')),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: _rowOf(id),
              matching: _text(
                '${isolate('APU')}\u00A0· '
                '${l10n.programmeFeePerYear(ltr('5800'))}',
              ),
            ),
            findsOneWidget,
          );
        }
        expect(_text(l10n.savedAccountNote), findsOneWidget);
        expect(find.byIcon(AppIcons.cloud), findsOneWidget);
        expect(find.byIcon(AppIcons.heart), findsNWidgets(3));
        expect(find.byType(AppListCard), findsOneWidget);
      });
    }

    testWidgets('one programme reads "1 programme"; the count follows the '
        'list', (tester) async {
      await pumpSaved(tester, saved: SavedLoaded([_row(1)]));
      expect(_text(_en.savedCount(1)), findsOneWidget);
      setList(_three);
      await tester.pumpAndSettle();
      expect(_text(_en.savedCount(3)), findsOneWidget);
    });

    testWidgets('missing optional data shows no empty label: with no fee the '
        'line is the university alone', (tester) async {
      await pumpSaved(
        tester,
        saved: SavedLoaded([_row(1, fee: null), _row(2)]),
      );
      expect(
        find.descendant(of: _rowOf(1), matching: _text(isolate('APU'))),
        findsOneWidget,
      );
      expect(find.textContaining('· '), findsOneWidget);
      expect(
        find.textContaining(_en.programmeFeePerYear('').trim()),
        findsOneWidget,
      );
    });

    testWidgets('a row without a logo keeps the logo tile as a placeholder', (
      tester,
    ) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      expect(find.byType(LogoTile), findsNWidgets(3));
    });

    testWidgets('in Arabic the logo sits at the right and the heart at the '
        'left', (tester) async {
      await pumpSaved(
        tester,
        saved: SavedLoaded(_three),
        locale: const Locale('ar'),
      );
      final logo = tester.getRect(
        find.descendant(of: _rowOf(1), matching: find.byType(LogoTile)),
      );
      final heart = tester.getRect(_heart(1));
      final card = tester.getRect(find.byType(AppListCard));
      expect(logo.right, greaterThan(card.center.dx));
      expect(heart.left, lessThan(card.center.dx));
    });

    testWidgets('in English the logo sits at the left and the heart at the '
        'right', (tester) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      final logo = tester.getRect(
        find.descendant(of: _rowOf(1), matching: find.byType(LogoTile)),
      );
      final card = tester.getRect(find.byType(AppListCard));
      expect(logo.left, lessThan(card.center.dx));
      expect(tester.getRect(_heart(1)).right, greaterThan(card.center.dx));
    });

    testWidgets('hearts take taps across 48 and rows are at least that tall', (
      tester,
    ) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      expectMinTapTarget(tester, find.byType(AppBareIconButton));
      expectMinTapTarget(tester, find.byType(AppListRow));
      expectMinTapTarget(tester, find.byType(AppButton));
    });

    testWidgets('a screen reader gets the row as one item and the heart as '
        'its own button, named for the programme', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSaved(
        tester,
        saved: SavedLoaded([_row(1, name: 'Diploma in Accounting')]),
      );
      expect(
        find.bySemanticsLabel(
          RegExp('Diploma in Accounting.*APU.*5800', dotAll: true),
        ),
        findsOneWidget,
      );
      final heart = tester.getSemantics(_heart(1));
      expect(
        heart.label,
        _en.savedHeartRemove(ltr('Diploma in Accounting')),
      );
      expect(heart.flagsCollection.isButton, isTrue);
      semantics.dispose();
    });

    testWidgets('the heart is announced in Arabic too', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSaved(
        tester,
        saved: SavedLoaded([_row(1, name: 'Diploma in Accounting')]),
        locale: const Locale('ar'),
      );
      expect(
        tester.getSemantics(_heart(1)).label,
        _ar.savedHeartRemove(ltr('Diploma in Accounting')),
      );
      semantics.dispose();
    });
  });

  group('PTS 2: Compare', () {
    testWidgets('hidden with one programme, shown with two', (tester) async {
      await pumpSaved(tester, saved: SavedLoaded([_row(1)]));
      expect(_text(_en.savedCompare), findsNothing);
      setList([_row(1), _row(2)]);
      await tester.pumpAndSettle();
      expect(_text(_en.savedCompare), findsOneWidget);
      expect(find.byIcon(AppIcons.columns3), findsOneWidget);
    });

    testWidgets('it enters pick mode itself, with nothing ticked', (
      tester,
    ) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, _en.savedCompare),
      );
      expect(button.onPressed, isNotNull);
      await tester.tap(_text(_en.savedCompare));
      await tester.pumpAndSettle();
      expect(_text(_en.savedSelectedCount(0, 3)), findsOneWidget);
    });
  });

  group('PTS 2: F.3 empty', () {
    for (final (locale, l10n) in [
      (const Locale('en'), _en),
      (const Locale('ar'), _ar),
    ]) {
      testWidgets('the message and Explore programmes in '
          '${locale.languageCode}', (tester) async {
        await pumpSaved(tester, locale: locale);
        expect(_text(l10n.savedSubtitle), findsOneWidget);
        expect(_text(l10n.savedEmptyTitle), findsOneWidget);
        expect(_text(l10n.savedEmptyBody), findsOneWidget);
        expect(_text(l10n.savedExploreProgrammes), findsOneWidget);
        expect(find.byIcon(AppIcons.heart), findsOneWidget);
        expect(find.byType(AppListCard), findsNothing);
        expect(_text(l10n.savedCompare), findsNothing);
      });
    }

    testWidgets('Explore programmes goes to Explore', (tester) async {
      await pumpSaved(tester);
      await tester.tap(_text(_en.savedExploreProgrammes));
      await tester.pumpAndSettle();
      expect(_text('at ${AppRoutes.explorePath}'), findsOneWidget);
    });

    testWidgets('removing the last row ends on F.3', (tester) async {
      when(() => remove(any())).thenAnswer((_) async {
        setList([]);
        return const Right(RemoveOutcome.removed);
      });
      await pumpSaved(tester, saved: SavedLoaded([_row(1)]));
      await tester.tap(_heart(1));
      await showSnack(tester);
      expect(_text(_en.savedEmptyTitle), findsOneWidget);
      expect(_text(_en.savedRemoved), findsOneWidget);
      await dismissSnack(tester);
    });
  });

  group('PTS 2: F.5 error and F.6 offline', () {
    testWidgets('F.5: the message, no list, and Try again loads again', (
      tester,
    ) async {
      await pumpSaved(tester, saved: const SavedFailed(_server));
      expect(_text(_en.savedSubtitle), findsOneWidget);
      expect(_text(_en.savedErrorTitle), findsOneWidget);
      expect(_text(_en.savedErrorBody), findsOneWidget);
      expect(find.byIcon(AppIcons.circleAlert), findsOneWidget);
      expect(find.byType(AppBanner), findsNothing);

      when(() => load(any())).thenAnswer((_) async {
        setList(_three);
        return Right(_three);
      });
      await tester.tap(_text(_en.savedTryAgain));
      await tester.pumpAndSettle();

      verify(() => load(const LoadSavedParams())).called(1);
      expect(_rowOf(1), findsOneWidget);
      expect(_text(_en.savedErrorTitle), findsNothing);
    });

    testWidgets('F.6: the offline bar, the message, and Try again', (
      tester,
    ) async {
      await pumpSaved(tester, saved: const SavedFailed(_network));
      expect(_text(_en.offlineBanner), findsOneWidget);
      expect(find.byIcon(AppIcons.wifiOff), findsOneWidget);
      expect(_text(_en.savedOfflineTitle), findsOneWidget);
      expect(_text(_en.savedOfflineBody), findsOneWidget);
      expect(find.byIcon(AppIcons.cloudOff), findsOneWidget);

      await tester.tap(_text(_en.savedTryAgain));
      await tester.pumpAndSettle();
      verify(() => load(const LoadSavedParams())).called(1);
    });

    testWidgets('a phone that is offline shows the bar over the list too, '
        'once', (tester) async {
      await pumpSaved(
        tester,
        saved: SavedLoaded(_three),
        connection: ConnectivityStatus.offline,
      );
      expect(_text(_en.offlineBanner), findsOneWidget);
      expect(find.byIcon(AppIcons.wifiOff), findsOneWidget);
      expect(_rowOf(1), findsOneWidget);
    });

    testWidgets('F.6 on a phone that is offline has one bar, not two', (
      tester,
    ) async {
      await pumpSaved(
        tester,
        saved: const SavedFailed(_network),
        connection: ConnectivityStatus.offline,
      );
      expect(find.byIcon(AppIcons.wifiOff), findsOneWidget);
    });

    testWidgets('both read in Arabic', (tester) async {
      await pumpSaved(
        tester,
        saved: const SavedFailed(_server),
        locale: const Locale('ar'),
      );
      expect(_text(_ar.savedErrorTitle), findsOneWidget);
      expect(_text(_ar.savedTryAgain), findsOneWidget);
      setList(_three);
      store.add(const SavedFailed(_network));
      await tester.pumpAndSettle();
      expect(_text(_ar.savedOfflineTitle), findsOneWidget);
      expect(_text(_ar.offlineBanner), findsOneWidget);
    });

    testWidgets('Try again is a 48 target', (tester) async {
      await pumpSaved(tester, saved: const SavedFailed(_server));
      expectMinTapTarget(tester, find.byType(AppButton));
    });
  });

  group('PTS 2: pull to refresh', () {
    testWidgets('a pull asks the server again; the list stays meanwhile', (
      tester,
    ) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      final answer = Completer<Either<Failure, List<SavedProgramme>>>();
      when(() => load(any())).thenAnswer((_) => answer.future);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 400),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      verify(() => load(const LoadSavedParams(refresh: true))).called(1);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(_rowOf(1), findsOneWidget);

      setList([_row(1), _row(2), _row(3), _row(4)]);
      answer.complete(Right(_three));
      await tester.pumpAndSettle();
      expect(_rowOf(4), findsOneWidget);
      expect(_text(_en.savedCount(4)), findsOneWidget);
    });

    testWidgets('a pull that fails keeps the list and shows the failure', (
      tester,
    ) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      when(() => load(any())).thenAnswer((_) async => const Left(_server));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 400),
      );
      await showSnack(tester);
      await tester.pump(const Duration(seconds: 1));

      expect(_rowOf(1), findsOneWidget);
      expect(_text(failureMessage(_server, _en)), findsOneWidget);
      await dismissSnack(tester);
    });

    testWidgets('F.3 takes the pull too', (tester) async {
      await pumpSaved(tester);
      when(() => load(any())).thenAnswer((_) async {
        setList(_three);
        return Right(_three);
      });

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 400),
      );
      await tester.pumpAndSettle();

      verify(() => load(const LoadSavedParams(refresh: true))).called(1);
      expect(_rowOf(1), findsOneWidget);
    });
  });

  group('PTS 2: removing', () {
    testWidgets('the row goes at once, "Removed from Saved" shows with Undo, '
        'and Undo brings it back at its place (US7 #2)', (tester) async {
      when(() => remove(any())).thenAnswer((_) async {
        setList([_three[0], _three[2]]);
        return const Right(RemoveOutcome.removed);
      });
      when(() => save(any())).thenAnswer((_) async {
        setList(_three);
        return const Right(SaveOutcome.saved);
      });
      await pumpSaved(tester, saved: SavedLoaded(_three));

      await tester.tap(_heart(2));
      await showSnack(tester);

      expect(_rowOf(2), findsNothing);
      expect(_text(_en.savedCount(2)), findsOneWidget);
      expect(_text(_en.savedRemoved), findsOneWidget);
      verify(() => remove(2)).called(1);

      await tester.tap(_text(_en.savedUndo));
      await tester.pumpAndSettle();

      verify(() => save(SaveProgrammeParams(_three[1], at: 1))).called(1);
      expect(_rowOf(2), findsOneWidget);
      expect(
        tester.getTopLeft(_rowOf(1)).dy,
        lessThan(tester.getTopLeft(_rowOf(2)).dy),
      );
      expect(
        tester.getTopLeft(_rowOf(2)).dy,
        lessThan(tester.getTopLeft(_rowOf(3)).dy),
      );
      expect(_text(_en.savedCount(3)), findsOneWidget);
      await dismissSnack(tester);
    });

    testWidgets('a removal the server refuses brings the row back with '
        "F.8's text, and Retry removes again (US7 #3)", (tester) async {
      var calls = 0;
      when(() => remove(any())).thenAnswer((_) async {
        calls++;
        setList([_three[0], _three[2]]);
        if (calls == 1) {
          setList(_three);
          return const Left(_server);
        }
        return const Right(RemoveOutcome.removed);
      });
      await pumpSaved(tester, saved: SavedLoaded(_three));

      await tester.tap(_heart(2));
      await showSnack(tester);

      expect(_rowOf(2), findsOneWidget);
      expect(_text(_en.savedRemoveFailed), findsOneWidget);
      expect(_text(_en.savedRemoved), findsNothing);

      await tester.tap(_text(_en.savedRetry));
      await showSnack(tester);

      verify(() => remove(2)).called(2);
      expect(_rowOf(2), findsNothing);
      expect(_text(_en.savedRemoved), findsOneWidget);
      await dismissSnack(tester);
    });

    testWidgets('offline: the offline message shows and nothing changes '
        '(FR-023)', (tester) async {
      when(() => remove(any())).thenAnswer((_) async => const Left(_network));
      await pumpSaved(tester, saved: SavedLoaded(_three));

      await tester.tap(_heart(2));
      await showSnack(tester);

      expect(_rowOf(2), findsOneWidget);
      expect(_text(_en.offlineBanner), findsOneWidget);
      expect(_text(_en.savedRemoved), findsNothing);
      await dismissSnack(tester);
    });

    testWidgets('an Undo that fails shows F.8 with Retry', (tester) async {
      when(() => remove(any())).thenAnswer((_) async {
        setList([_three[0], _three[2]]);
        return const Right(RemoveOutcome.removed);
      });
      when(() => save(any())).thenAnswer((_) async => const Left(_server));
      await pumpSaved(tester, saved: SavedLoaded(_three));

      await tester.tap(_heart(2));
      await showSnack(tester);
      await tester.tap(_text(_en.savedUndo));
      await showSnack(tester);

      expect(_text(_en.savedSaveFailed), findsOneWidget);
      expect(_text(_en.savedRetry), findsOneWidget);
      expect(_rowOf(2), findsNothing);
      await dismissSnack(tester);
    });

    testWidgets('the snackbar is in Arabic too', (tester) async {
      when(() => remove(any())).thenAnswer((_) async {
        setList([_three[0], _three[2]]);
        return const Right(RemoveOutcome.removed);
      });
      await pumpSaved(
        tester,
        saved: SavedLoaded(_three),
        locale: const Locale('ar'),
      );
      await tester.tap(_heart(2));
      await showSnack(tester);
      expect(_text(_ar.savedRemoved), findsOneWidget);
      expect(_text(_ar.savedUndo), findsOneWidget);
      await dismissSnack(tester);
    });

    testWidgets('a heart with a write in flight is disabled', (tester) async {
      await pumpSaved(tester, saved: SavedLoaded(_three, const {2}));
      expect(tester.widget<AppBareIconButton>(_heart(2)).onPressed, isNull);
      expect(tester.widget<AppBareIconButton>(_heart(1)).onPressed, isNotNull);
      await tester.tap(_heart(2));
      await tester.pump();
      verifyNever(() => remove(any()));
    });
  });

  group('PTS 2: opening a programme', () {
    testWidgets("a row tap opens that programme's P.1 over the tabs, and back "
        'returns to Saved (US7 #6)', (tester) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));

      await tester.tap(
        find.descendant(of: _rowOf(2), matching: find.byType(AppListRow)),
      );
      await tester.pumpAndSettle();

      expect(_text('at ${AppRoutes.programmeLocation(2)}'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(_rowOf(2), findsOneWidget);
    });

    testWidgets('the heart does not open it', (tester) async {
      when(() => remove(any())).thenAnswer((_) async => const Left(_network));
      await pumpSaved(tester, saved: SavedLoaded(_three));
      await tester.tap(_heart(2));
      await showSnack(tester);
      expect(find.textContaining('at /explore'), findsNothing);
      await dismissSnack(tester);
    });
  });

  group('F.2: pick to compare', () {
    /// F.1's Compare button, then the page in pick mode.
    Future<void> enterPicking(WidgetTester tester) async {
      await tester.tap(_text(_en.savedCompare));
      await tester.pumpAndSettle();
    }

    Future<void> tick(WidgetTester tester, int id) async {
      // A row under the bottom bar would hand the tap to the button.
      await tester.ensureVisible(_rowOf(id));
      await tester.tap(_rowOf(id));
      await tester.pumpAndSettle();
    }

    final bar = find.byType(AppActionBar);
    Finder barButton() =>
        find.descendant(of: bar, matching: find.byType(AppButton));
    AppButton barButtonWidget(WidgetTester tester) =>
        tester.widget<AppButton>(barButton());
    final cancel = find.byType(NavActionLink);
    AppCheckboxRow checkbox(WidgetTester tester, int id) =>
        tester.widget<AppCheckboxRow>(_rowOf(id));
    final five = [for (var id = 1; id <= 5; id++) _row(id)];

    testWidgets('Compare enters pick mode and Cancel leaves it', (
      tester,
    ) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      expect(bar, findsNothing);
      await enterPicking(tester);

      // F.2: the header, the hint, rows to tick, no hearts, the button.
      expect(_text(_en.savedTitle), findsOneWidget);
      expect(_text(_en.savedSelectedCount(0, 3)), findsOneWidget);
      expect(_text(_en.savedCancel), findsOneWidget);
      expect(_text(_en.savedPickHint), findsOneWidget);
      expect(find.byType(AppCheckboxRow), findsNWidgets(3));
      expect(find.byType(AppBareIconButton), findsNothing);
      expect(_text(_en.savedAccountNote), findsNothing);
      expect(_text(_en.savedCount(3)), findsNothing);
      expect(bar, findsOneWidget);
      expect(find.byIcon(AppIcons.columns3), findsOneWidget);

      await tester.tap(cancel);
      await tester.pumpAndSettle();

      expect(_text(_en.savedCount(3)), findsOneWidget);
      expect(_text(_en.savedCancel), findsNothing);
      expect(bar, findsNothing);
      expect(find.byType(AppCheckboxRow), findsNothing);
      expect(find.byType(AppBareIconButton), findsNWidgets(3));
      // Entering again starts clean.
      await enterPicking(tester);
      expect(_text(_en.savedSelectedCount(0, 3)), findsOneWidget);
    });

    testWidgets('the page itself has no bottom bar: the shell hosts it', (
      tester,
    ) async {
      await pumpSaved(tester, saved: SavedLoaded(_three), shellBar: false);
      await enterPicking(tester);

      expect(_text(_en.savedSelectedCount(0, 3)), findsOneWidget);
      expect(find.byType(AppCheckboxRow), findsNWidgets(3));
      expect(bar, findsNothing);
      expect(_text(_en.savedCompareCount(0)), findsNothing);
    });

    testWidgets('the header counts the ticks, and the button follows: off '
        'with 0 and 1, on with 2', (tester) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      await enterPicking(tester);
      expect(_text(_en.savedCompareCount(0)), findsOneWidget);
      expect(barButtonWidget(tester).onPressed, isNull);

      await tick(tester, 1);
      expect(_text(_en.savedSelectedCount(1, 3)), findsOneWidget);
      expect(_text(_en.savedCompareCount(1)), findsOneWidget);
      expect(barButtonWidget(tester).onPressed, isNull);
      expect(checkbox(tester, 1).checked, isTrue);
      expect(checkbox(tester, 2).checked, isFalse);

      await tick(tester, 3);
      expect(_text(_en.savedSelectedCount(2, 3)), findsOneWidget);
      expect(_text(_en.savedCompareCount(2)), findsOneWidget);
      expect(barButtonWidget(tester).onPressed, isNotNull);

      await tick(tester, 3);
      expect(_text(_en.savedSelectedCount(1, 3)), findsOneWidget);
      expect(barButtonWidget(tester).onPressed, isNull);
    });

    testWidgets('a fourth programme cannot be ticked, and a screen reader '
        'hears the rows past the limit as disabled', (tester) async {
      final semantics = tester.ensureSemantics();
      var handed = 0;
      await pumpSaved(
        tester,
        saved: SavedLoaded(five),
        onCompare: (_) async {
          handed++;
          return true;
        },
      );
      await enterPicking(tester);
      for (final id in [1, 2]) {
        await tick(tester, id);
      }
      // Two ticked: the others can still be ticked.
      expect(checkbox(tester, 4).onChanged, isNotNull);

      await tick(tester, 3);
      expect(_text(_en.savedSelectedCount(3, 5)), findsOneWidget);
      expect(_text(_en.savedCompareCount(3)), findsOneWidget);
      // Disabled for the eye and for the ear.
      for (final id in [4, 5]) {
        expect(checkbox(tester, id).onChanged, isNull);
        final flags = tester.getSemantics(_rowOf(id)).flagsCollection;
        expect(flags.hasEnabledState, isTrue);
        expect(flags.isEnabled, isFalse);
        expect(flags.hasCheckedState, isTrue);
        expect(flags.isChecked, isFalse);
      }
      // The ticked ones stay live, and are announced as checked.
      for (final id in [1, 2, 3]) {
        final flags = tester.getSemantics(_rowOf(id)).flagsCollection;
        expect(flags.isEnabled, isTrue);
        expect(flags.isChecked, isTrue);
      }

      await tester.tap(_rowOf(4));
      await tester.pumpAndSettle();
      expect(_text(_en.savedSelectedCount(3, 5)), findsOneWidget);
      expect(checkbox(tester, 4).checked, isFalse);

      // Unticking one frees the rest.
      await tick(tester, 2);
      expect(_text(_en.savedSelectedCount(2, 5)), findsOneWidget);
      expect(checkbox(tester, 4).onChanged, isNotNull);
      await tick(tester, 4);
      expect(_text(_en.savedSelectedCount(3, 5)), findsOneWidget);
      expect(handed, 0);
      semantics.dispose();
    });

    testWidgets('the callback gets the ticked programmes in tick order, and '
        'pick mode ends when it answers true', (tester) async {
      final handOffs = <List<int>>[];
      await pumpSaved(
        tester,
        saved: SavedLoaded(five),
        onCompare: (picked) async {
          handOffs.add([for (final p in picked) p.programmeId]);
          return true;
        },
      );
      await enterPicking(tester);
      for (final id in [4, 1, 3]) {
        await tick(tester, id);
      }

      await tester.tap(barButton());
      await tester.pumpAndSettle();

      expect(handOffs, [
        [4, 1, 3],
      ]);
      expect(bar, findsNothing);
      expect(_text(_en.savedCount(5)), findsOneWidget);
      expect(find.byType(AppBareIconButton), findsNWidgets(5));
    });

    testWidgets('while the hand-off runs the button loads and takes one '
        'press, and the rows and Cancel hold still', (tester) async {
      final answer = Completer<bool>();
      var handed = 0;
      await pumpSaved(
        tester,
        saved: SavedLoaded(_three),
        onCompare: (_) {
          handed++;
          return answer.future;
        },
      );
      await enterPicking(tester);
      await tick(tester, 1);
      await tick(tester, 2);

      await tester.tap(barButton());
      await tester.pump();
      await tester.tap(barButton(), warnIfMissed: false);
      await tester.pump();

      expect(handed, 1);
      expect(barButtonWidget(tester).isLoading, isTrue);
      await tester.tap(_rowOf(3));
      await tester.pump();
      expect(_text(_en.savedSelectedCount(2, 3)), findsOneWidget);
      await tester.tap(_rowOf(1));
      await tester.pump();
      expect(_text(_en.savedSelectedCount(2, 3)), findsOneWidget);
      expect(tester.widget<NavActionLink>(cancel).onTap, isNull);
      expect(find.byType(AppCheckboxRow), findsNWidgets(3));

      answer.complete(true);
      await tester.pumpAndSettle();
      expect(bar, findsNothing);
    });

    testWidgets('on false it stays in pick mode with the ticks, and the '
        'button works again', (tester) async {
      final answers = [false, true];
      var handed = 0;
      await pumpSaved(
        tester,
        saved: SavedLoaded(_three),
        onCompare: (_) async => answers[handed++],
      );
      await enterPicking(tester);
      await tick(tester, 2);
      await tick(tester, 3);

      await tester.tap(barButton());
      await tester.pumpAndSettle();

      expect(handed, 1);
      expect(_text(_en.savedSelectedCount(2, 3)), findsOneWidget);
      expect(checkbox(tester, 2).checked, isTrue);
      expect(checkbox(tester, 3).checked, isTrue);
      expect(barButtonWidget(tester).isLoading, isFalse);
      expect(barButtonWidget(tester).onPressed, isNotNull);
      expect(tester.widget<NavActionLink>(cancel).onTap, isNotNull);

      await tester.tap(barButton());
      await tester.pumpAndSettle();
      expect(handed, 2);
      expect(bar, findsNothing);
    });

    testWidgets('a list that shrinks under pick mode drops the ticks that '
        'left, then ends pick mode below two programmes', (tester) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      await enterPicking(tester);
      await tick(tester, 1);
      await tick(tester, 2);

      // A refresh that no longer has programme 1.
      setList([_three[1], _three[2]]);
      await tester.pumpAndSettle();
      expect(_text(_en.savedSelectedCount(1, 2)), findsOneWidget);
      expect(_rowOf(1), findsNothing);
      expect(checkbox(tester, 2).checked, isTrue);
      expect(barButtonWidget(tester).onPressed, isNull);

      setList([_three[2]]);
      await tester.pumpAndSettle();
      expect(bar, findsNothing);
      expect(find.byType(AppCheckboxRow), findsNothing);
      expect(_text(_en.savedCount(1)), findsOneWidget);
      expect(_text(_en.savedCompare), findsNothing);
    });

    testWidgets('a list wiped under pick mode (sign-out) ends it', (
      tester,
    ) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      await enterPicking(tester);
      await tick(tester, 1);

      current = const SavedIdle();
      store.add(current);
      await tester.pump();
      await tester.pump();
      expect(bar, findsNothing);
      expect(find.byType(AppCheckboxRow), findsNothing);
    });

    testWidgets('system back leaves pick mode first, keeping the tab', (
      tester,
    ) async {
      await pumpSaved(tester, saved: SavedLoaded(_three));
      await enterPicking(tester);
      await tick(tester, 1);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(bar, findsNothing);
      expect(_text(_en.savedCount(3)), findsOneWidget);
      expect(find.byType(AppBareIconButton), findsNWidgets(3));
    });

    testWidgets('system back waits while the hand-off runs', (tester) async {
      final answer = Completer<bool>();
      await pumpSaved(
        tester,
        saved: SavedLoaded(_three),
        onCompare: (_) => answer.future,
      );
      await enterPicking(tester);
      await tick(tester, 1);
      await tick(tester, 2);
      await tester.tap(barButton());
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(_text(_en.savedSelectedCount(2, 3)), findsOneWidget);

      answer.complete(false);
      await tester.pumpAndSettle();
    });

    testWidgets('the rows read as checkboxes and tap across 48', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSaved(
        tester,
        saved: SavedLoaded([_row(1, name: 'Diploma in Accounting'), _row(2)]),
      );
      await enterPicking(tester);
      await tick(tester, 1);

      expect(
        find.bySemanticsLabel(
          RegExp('Diploma in Accounting.*APU.*5800', dotAll: true),
        ),
        findsOneWidget,
      );
      expectMinTapTarget(tester, find.byType(AppCheckboxRow));
      expectMinTapTarget(tester, cancel);
      expectMinTapTarget(tester, barButton());
      semantics.dispose();
    });

    for (final (locale, l10n) in [
      (const Locale('en'), _en),
      (const Locale('ar'), _ar),
    ]) {
      final rtl = locale.languageCode == 'ar';

      testWidgets('${locale.languageCode}: the checkbox leads the row, the '
          'logo follows it, and Cancel ends the header', (tester) async {
        await pumpSaved(tester, saved: SavedLoaded(_three), locale: locale);
        await tester.tap(_text(l10n.savedCompare));
        await tester.pumpAndSettle();
        await tick(tester, 1);

        expect(_text(l10n.savedSelectedCount(1, 3)), findsOneWidget);
        expect(_text(l10n.savedPickHint), findsOneWidget);
        expect(_text(l10n.savedCompareCount(1)), findsOneWidget);

        final row = tester.getRect(_rowOf(1));
        final box = tester.getCenter(
          find.descendant(of: _rowOf(1), matching: find.byIcon(AppIcons.check)),
        );
        final logo = tester.getCenter(
          find.descendant(of: _rowOf(1), matching: find.byType(LogoTile)),
        );
        final title = tester.getRect(
          find.descendant(of: _rowOf(1), matching: _text(isolate('Diploma 1'))),
        );
        if (rtl) {
          expect(box.dx, greaterThan(logo.dx));
          expect(logo.dx, greaterThan(title.right - 1));
          expect(box.dx, greaterThan(row.center.dx));
        } else {
          expect(box.dx, lessThan(logo.dx));
          expect(logo.dx, lessThan(title.left + 1));
          expect(box.dx, lessThan(row.center.dx));
        }
        final action = tester.getCenter(cancel);
        final heading = tester.getCenter(_text(l10n.savedTitle));
        expect(rtl ? action.dx < heading.dx : action.dx > heading.dx, isTrue);
      });

      for (final ticks in [
        <int>[],
        [1, 2, 3],
      ]) {
        testWidgets('${locale.languageCode}: no overflow at 360 x 640 @1.3 '
            'with ${ticks.length} ticked and the longest names', (
          tester,
        ) async {
          await pumpSaved(
            tester,
            saved: SavedLoaded(_longNames),
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );
          // Below the fold at this size.
          await tester.ensureVisible(_text(l10n.savedCompare));
          await tester.tap(_text(l10n.savedCompare));
          await tester.pumpAndSettle();
          for (final id in ticks) {
            await tick(tester, id);
          }
          expectNoOverflow(tester);
          expect(bar, findsOneWidget);
          expect(
            tester.getRect(bar).bottom,
            lessThanOrEqualTo(ComponentLayout.smallSize.height),
          );
        });
      }

      testWidgets('${locale.languageCode}: no overflow while the hand-off '
          'runs', (tester) async {
        final answer = Completer<bool>();
        await pumpSaved(
          tester,
          saved: SavedLoaded(_longNames),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
          onCompare: (_) => answer.future,
        );
        await tester.ensureVisible(_text(l10n.savedCompare));
        await tester.tap(_text(l10n.savedCompare));
        await tester.pumpAndSettle();
        await tick(tester, 1);
        await tick(tester, 2);
        await tester.tap(barButton());
        await tester.pump();
        expectNoOverflow(tester);
        answer.complete(true);
        await tester.pumpAndSettle();
      });
    }
  });
}
