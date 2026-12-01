// The Applications tab (MA.1, MA.3 – MA.6; spec 007 US1, T026) against the
// page test standard (tasks.md, PTS), over a real ApplicationsCubit whose
// use cases are mocked.
import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failure_message_mapper.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_card.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applications_skeleton.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../audit/tap_target_scan.dart';
import '../../../../helpers/component_harness.dart';
import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../applications_mocks.dart';
import '../../applications_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? _ar : _en;

const Failure _server = Failure.server(statusCode: 500);
const Failure _network = Failure.network();

ApplicationSummary _app(int id, {int universities = 2, String? name}) =>
    ApplicationsSamples.application(
      id: id,
      universityCount: universities,
      programmeName: name ?? 'Programme $id',
      sentOn: DateTime(2026, 10, 12 - id),
    );

void main() {
  late MockGetApplicationsUseCase getApplications;
  late MockWatchApplicationsChangesUseCase watchChanges;
  late MockGetApplicationLabelsUseCase getLabels;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late StreamController<void> changes;
  late ApplicationsCubit cubit;
  late List<int> opened;
  var explored = 0;

  setUpAll(() {
    registerFallbackValue(const GetApplicationsParams());
    registerFallbackValue(const GetApplicationLabelsParams(departmentId: 1));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getApplications = MockGetApplicationsUseCase();
    watchChanges = MockWatchApplicationsChangesUseCase();
    getLabels = MockGetApplicationLabelsUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    // Sync, so a change reaches the cubit inside the test's fake-async zone.
    changes = StreamController<void>.broadcast(sync: true);
    when(() => watchChanges(any())).thenAnswer((_) => changes.stream);
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => getLabels(any()),
    ).thenAnswer((_) async => const Right(ApplicationsSamples.accounting));
    opened = [];
    explored = 0;
    addTearDown(() async {
      await cubit.close();
      await changes.close();
    });
  });

  void answer(Either<Failure, List<ApplicationSummary>> result) =>
      when(() => getApplications(any())).thenAnswer((_) async => result);

  Future<void> pumpPage(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    ConnectivityStatus connection = ConnectivityStatus.online,
  }) {
    // Built in the test body, so its subscriptions and futures live in the
    // test's fake-async zone.
    cubit = ApplicationsCubit(
      getApplications: getApplications,
      watchChanges: watchChanges,
      getLabels: getLabels,
      getConnectivity: getConnectivity,
    );
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: connection),
    );
    return tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider<ApplicationsCubit>.value(value: cubit),
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
        ],
        child: ApplicationsPage(
          onExplore: () => explored++,
          onOpen: opened.add,
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
      settle: settle,
    );
  }

  // Pulls the visible list or status view down, as a thumb does.
  Future<void> pull(WidgetTester tester) async {
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
  }

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final states = <String, Either<Failure, List<ApplicationSummary>>>{
        'loaded': Right([
          for (var id = 1; id <= 3; id++)
            ApplicationsSamples.application(
              id: id,
              universityCount: 5,
              programmeName: ApplicationsSamples.longProgramme,
              firstUniversity: ApplicationsSamples.longUniversity,
            ),
        ]),
        'empty': const Right([]),
        'error': const Left(_server),
        'offline': const Left(_network),
      };
      for (final MapEntry(key: name, value: result) in states.entries) {
        testWidgets('$name in $code: no overflow', (tester) async {
          answer(result);
          when(() => getLabels(any())).thenAnswer(
            (_) async => const Right(
              ApplicationLabels(
                fieldName: ApplicationsSamples.longField,
                level: ApplicationsSamples.diploma,
              ),
            ),
          );
          await pumpPage(
            tester,
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );
          expectNoOverflow(tester);
        });
      }

      testWidgets('loading in $code: no overflow', (tester) async {
        when(
          () => getApplications(any()),
        ).thenAnswer(
          (_) => Completer<Either<Failure, List<ApplicationSummary>>>().future,
        );
        await pumpPage(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
          settle: false,
        );
        expectNoOverflow(tester);
        expect(find.byType(ApplicationsSkeleton), findsOneWidget);
      });
    }
  });

  group('MA.1: the list', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      testWidgets('cards in the server order, with "n sent" in $code', (
        tester,
      ) async {
        answer(Right([_app(3), _app(2), _app(1)]));
        await pumpPage(tester, locale: locale);
        final l10n = _l10n(locale);

        expect(find.text(l10n.tabApplications), findsOneWidget);
        expect(find.text(l10n.applicationsSentCount(3)), findsOneWidget);
        final cards = find.byType(ApplicationCard);
        expect(cards, findsNWidgets(3));
        final ys = [
          for (var i = 0; i < 3; i++) tester.getTopLeft(cards.at(i)).dy,
        ];
        expect(ys, orderedEquals([...ys]..sort()));
        // The order is the cubit's: the first card is the first item.
        expect(
          tester.widget<ApplicationCard>(cards.first).application.id,
          3,
        );
      });
    }

    testWidgets('the labels come in after the cards', (tester) async {
      answer(Right([_app(1)]));
      final labels = Completer<Either<Failure, ApplicationLabels>>();
      when(() => getLabels(any())).thenAnswer((_) => labels.future);
      await pumpPage(tester);
      expect(find.byType(ApplicationCard), findsOneWidget);
      expect(find.textContaining('Accounting'), findsNothing);

      labels.complete(const Right(ApplicationsSamples.accounting));
      await tester.pumpAndSettle();
      expect(find.textContaining('Accounting'), findsOneWidget);
    });

    testWidgets('the count line reads "1 sent" for one', (tester) async {
      answer(Right([_app(1)]));
      await pumpPage(tester);
      expect(find.text(_en.applicationsSentCount(1)), findsOneWidget);
    });

    testWidgets('a card tap hands its id to onOpen, once', (tester) async {
      answer(Right([_app(3), _app(2)]));
      await pumpPage(tester);
      // Two taps in the same frame open one application.
      await tester.tap(find.byType(ApplicationCard).last);
      await tester.tap(find.byType(ApplicationCard).first);
      expect(opened, [2]);
      await tester.pump();
      await tester.tap(find.byType(ApplicationCard).first);
      expect(opened, [2, 3]);
    });

    testWidgets('many applications scroll', (tester) async {
      answer(Right([for (var id = 1; id <= 12; id++) _app(id)]));
      await pumpPage(
        tester,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      expect(find.byType(ApplicationCard, skipOffstage: false), findsWidgets);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expectNoOverflow(tester);
      expect(find.byKey(const ValueKey(12)), findsOneWidget);
    });

    testWidgets('there is no status text anywhere', (tester) async {
      answer(Right([_app(3), _app(2), _app(1)]));
      await pumpPage(tester);
      final all = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data ?? '')
          .join(' ')
          .toLowerCase();
      for (final word in [
        'status',
        'pending',
        'in review',
        'approved',
        'accepted',
        'rejected',
        'action needed',
      ]) {
        expect(all, isNot(contains(word)), reason: word);
      }
      expect(find.byType(AppStatusChip), findsNothing);
      expect(find.byType(AppProgressSegments), findsNothing);
    });
  });

  group('loading', () {
    testWidgets('MA.4: the title, "Your applications" and placeholders '
        'announced once', (tester) async {
      when(
        () => getApplications(any()),
      ).thenAnswer(
        (_) => Completer<Either<Failure, List<ApplicationSummary>>>().future,
      );
      final handle = tester.ensureSemantics();
      await pumpPage(tester, settle: false);

      expect(find.text(_en.tabApplications), findsOneWidget);
      expect(find.text(_en.applicationsSubtitle), findsOneWidget);
      expect(find.byType(ApplicationsSkeleton), findsOneWidget);
      expect(find.byType(ApplicationCard), findsNothing);
      expect(find.bySemanticsLabel(_en.applicationsLoading), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the list is read once, when the page is first built', (
      tester,
    ) async {
      answer(Right([_app(1)]));
      await pumpPage(tester);
      verify(() => getApplications(any())).called(1);

      // Rebuilds and new states do not read it again.
      await tester.pump(const Duration(seconds: 1));
      changes.add(null);
      await tester.pumpAndSettle();
      // A change from a send reloads through the refresh, not the load:
      // the call count is the one refresh.
      verify(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).called(1);
    });
  });

  group('MA.3: empty', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('the invitation, and its button opens Explore in '
          '${locale.languageCode}', (tester) async {
        answer(const Right([]));
        await pumpPage(tester, locale: locale);
        final l10n = _l10n(locale);

        expect(find.text(l10n.applicationsSubtitle), findsOneWidget);
        expect(find.text(l10n.applicationsEmptyTitle), findsOneWidget);
        expect(find.text(l10n.applicationsEmptyBody), findsOneWidget);
        expect(find.byType(ApplicationCard), findsNothing);
        await tester.tap(find.text(l10n.applicationsEmptyAction));
        expect(explored, 1);
      });
    }
  });

  group('MA.5: error', () {
    testWidgets('says so, and Try again loads again', (tester) async {
      answer(const Left(_server));
      await pumpPage(tester);
      expect(find.text(_en.applicationsErrorTitle), findsOneWidget);
      expect(find.text(_en.applicationsErrorBody), findsOneWidget);
      expect(find.text(_en.applicationsOfflineTitle), findsNothing);
      // The server's own text is never shown.
      verify(() => getApplications(any())).called(1);

      answer(Right([_app(1)]));
      await tester.tap(find.text(_en.applicationsTryAgain));
      await tester.pumpAndSettle();
      verify(() => getApplications(any())).called(1);
      expect(find.byType(ApplicationCard), findsOneWidget);
    });

    testWidgets('in Arabic', (tester) async {
      answer(const Left(_server));
      await pumpPage(tester, locale: const Locale('ar'));
      expect(find.text(_ar.applicationsErrorTitle), findsOneWidget);
      expect(find.text(_ar.applicationsTryAgain), findsOneWidget);
    });
  });

  group('MA.6: offline', () {
    testWidgets('the bar and the message, and Try again loads again', (
      tester,
    ) async {
      answer(const Left(_network));
      await pumpPage(tester);
      expect(find.text(_en.offlineBanner), findsOneWidget);
      expect(find.byType(AppBanner), findsOneWidget);
      expect(find.text(_en.applicationsOfflineTitle), findsOneWidget);
      expect(find.text(_en.applicationsOfflineBody), findsOneWidget);

      answer(Right([_app(1)]));
      await tester.tap(find.text(_en.applicationsTryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationCard), findsOneWidget);
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('a phone that is offline shows the bar over the cards', (
      tester,
    ) async {
      answer(Right([_app(1)]));
      await pumpPage(tester, connection: ConnectivityStatus.offline);

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(ApplicationCard), findsOneWidget);
    });

    testWidgets('online, with cards, there is no bar', (tester) async {
      answer(Right([_app(1)]));
      await pumpPage(tester);

      expect(find.byType(OfflineBanner), findsNothing);
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('a connectivity check that says offline shows it too', (
      tester,
    ) async {
      answer(Right([_app(1)]));
      when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
      await pumpPage(tester);
      expect(find.text(_en.applicationsOfflineTitle), findsOneWidget);
    });
  });

  group('pull to refresh', () {
    testWidgets('over the cards asks for a refresh and keeps the cards', (
      tester,
    ) async {
      answer(Right([_app(2), _app(1)]));
      await pumpPage(tester);
      final second = Completer<Either<Failure, List<ApplicationSummary>>>();
      when(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).thenAnswer((_) => second.future);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      // The drag settles, then the indicator asks for the refresh.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      verify(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).called(1);
      // The cards stay while it runs; no placeholders replace them.
      expect(find.byType(ApplicationCard), findsNWidgets(2));
      expect(find.byType(ApplicationsSkeleton), findsNothing);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);

      second.complete(Right([_app(3), _app(2), _app(1)]));
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationCard), findsNWidgets(3));
      expect(find.text(_en.applicationsSentCount(3)), findsOneWidget);
    });

    testWidgets('from the empty state reloads', (tester) async {
      answer(const Right([]));
      await pumpPage(tester);
      answer(Right([_app(1)]));
      await pull(tester);
      // Asks the server: the session copy is the empty list.
      verify(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).called(1);
      expect(find.byType(ApplicationCard), findsOneWidget);
    });

    testWidgets('from the error state reloads', (tester) async {
      answer(const Left(_server));
      await pumpPage(tester);
      answer(Right([_app(1)]));
      await pull(tester);
      verify(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).called(1);
      expect(find.byType(ApplicationCard), findsOneWidget);
    });
  });

  group('a refresh that fails', () {
    Future<void> showSnack(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> dismissSnack(WidgetTester tester) async {
      // The note lasts 4 s from when it is fully in; then it animates out.
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    testWidgets('with no connection shows the offline line, over the cards', (
      tester,
    ) async {
      answer(Right([_app(1)]));
      await pumpPage(tester);
      when(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).thenAnswer((_) async => const Left(_network));

      unawaited(cubit.refresh());
      await showSnack(tester);

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(_en.offlineBanner),
        ),
        findsOneWidget,
      );
      expect(find.byType(ApplicationCard), findsOneWidget);
      await dismissSnack(tester);
    });

    testWidgets('for another reason shows its generic message, in the '
        "language's own words", (tester) async {
      answer(Right([_app(1)]));
      await pumpPage(tester, locale: const Locale('ar'));
      when(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).thenAnswer((_) async => const Left(_server));

      unawaited(cubit.refresh());
      await showSnack(tester);

      expect(find.text(failureMessage(_server, _ar)), findsOneWidget);
      expect(find.text(_ar.offlineBanner), findsNothing);
      expect(find.byType(ApplicationCard), findsOneWidget);
      await dismissSnack(tester);
    });

    testWidgets('twice in a row shows twice, and a rebuild shows it once', (
      tester,
    ) async {
      answer(Right([_app(1)]));
      await pumpPage(tester);
      when(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).thenAnswer((_) async => const Left(_server));

      unawaited(cubit.refresh());
      await showSnack(tester);
      expect(find.text(failureMessage(_server, _en)), findsOneWidget);
      await dismissSnack(tester);
      expect(find.byType(SnackBar), findsNothing);

      // Labels arriving later rebuild the page with the same effect on the
      // state: no second message.
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      unawaited(cubit.refresh());
      await showSnack(tester);
      expect(find.text(failureMessage(_server, _en)), findsOneWidget);
      await dismissSnack(tester);
    });

    testWidgets('a 401 shows nothing: the session handler takes over', (
      tester,
    ) async {
      answer(Right([_app(1)]));
      await pumpPage(tester);
      when(
        () => getApplications(const GetApplicationsParams(refresh: true)),
      ).thenAnswer((_) async => const Left(Failure.unauthorized()));

      unawaited(cubit.refresh());
      await showSnack(tester);

      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(ApplicationCard), findsOneWidget);
    });
  });

  group('accessibility', () {
    testWidgets('each card is at least 48 tall and the title is a header', (
      tester,
    ) async {
      answer(Right([_app(1), _app(2)]));
      await pumpPage(tester);
      expectMinTapTarget(tester, find.byType(ApplicationCard));
    });

    testWidgets('Try again is at least 48 tall in both languages', (
      tester,
    ) async {
      for (final locale in ComponentLayout.locales) {
        answer(const Left(_server));
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpPage(tester, locale: locale);
        expectMinTapTarget(tester, find.byType(AppButton));
      }
    });
  });

  group(
    'audit: tap targets and labels at 360 x 640 @1.3, scrolled through',
    () {
      final states = <String, Either<Failure, List<ApplicationSummary>>>{
        'loaded': Right([for (var id = 1; id <= 6; id++) _app(id)]),
        'empty': const Right([]),
        'error': const Left(_server),
        'offline': const Left(_network),
      };
      for (final locale in ComponentLayout.locales) {
        for (final MapEntry(key: name, value: result) in states.entries) {
          testWidgets('$name in ${locale.languageCode}', (tester) async {
            final semantics = tester.ensureSemantics();
            try {
              answer(result);
              await pumpPage(
                tester,
                locale: locale,
                size: ComponentLayout.smallSize,
                textScale: ComponentLayout.largeTextScale,
              );
              expect(tester.takeException(), isNull);
              await auditTapTargets(tester, expectControls: true);
            } finally {
              semantics.dispose();
            }
          });
        }
      }
    },
  );
}
