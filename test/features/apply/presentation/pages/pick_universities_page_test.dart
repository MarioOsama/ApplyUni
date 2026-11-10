// Pick universities (AP.3 / AP.4; spec 006 US1, T029) against the page test
// standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/pick_universities_page.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/offerings_limit_note.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../catalogue/catalogue_samples.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const String _longProgramme = 'Bachelor of Mechanical Engineering with Honours';

Programme _subject({String name = 'Diploma in Accounting'}) =>
    ApplySamples.programme(name: name);

/// 13 universities, the first the start; [longNames] gives each the longest
/// name in the catalogue.
List<Offering> _offerings({int count = 13, bool longNames = false}) => [
  for (var id = 1; id <= count; id++)
    ApplySamples.offering(
      id,
      name: longNames
          ? CatalogueSamples.longestUniversityName
          : 'University $id',
      programme: ApplySamples.programme(
        id: 100 + id,
        universityId: id,
        name: longNames ? _longProgramme : 'Diploma in Accounting',
      ),
    ),
];

PickUniversitiesState _loaded({
  List<Offering>? offerings,
  Set<int> picked = const {1, 2},
  bool showAll = false,
  Programme? subject,
}) => PickUniversitiesState(
  status: PickUniversitiesStatus.success,
  subject: subject ?? _subject(),
  startUniversityId: 1,
  offerings: offerings ?? _offerings(),
  picked: picked,
  showAll: showAll,
);

Finder _row(int universityId) => find.byKey(ValueKey(universityId));

void main() {
  late MockPickUniversitiesCubit cubit;
  late MockConnectivityCubit connectivity;
  late GoRouter router;

  setUpAll(() => registerFallbackValue(ApplySamples.offering(1)));

  setUp(() {
    cubit = MockPickUniversitiesCubit();
    connectivity = MockConnectivityCubit();
    when(() => cubit.retry()).thenAnswer((_) async {});
  });

  /// Pumps AP.3 pushed over a stand-in P.1 at `/explore/programme/1`, or
  /// opened alone when [alone].
  Future<void> pumpPick(
    WidgetTester tester,
    PickUniversitiesState state, {
    ConnectivityStatus status = ConnectivityStatus.online,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool alone = false,
    bool settle = true,
  }) async {
    whenListen(
      cubit,
      const Stream<PickUniversitiesState>.empty(),
      initialState: state,
    );
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: status),
    );
    Widget location(BuildContext _, GoRouterState route) =>
        Scaffold(body: Text('at ${route.uri}'));
    router = GoRouter(
      initialLocation: alone
          ? AppRoutes.pickUniversitiesPath
          : AppRoutes.programmeLocation(1),
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: location,
          routes: [
            GoRoute(path: 'programme/:id', builder: location),
            GoRoute(
              path: 'pick-universities',
              builder: (_, _) => MultiBlocProvider(
                providers: [
                  BlocProvider<PickUniversitiesCubit>.value(value: cubit),
                  BlocProvider<ConnectivityCubit>.value(value: connectivity),
                ],
                child: const PickUniversitiesPage(),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      locale: locale,
      size: size,
      textScale: textScale,
      settle: false,
    );
    if (!alone) unawaited(router.push(AppRoutes.pickUniversitiesPath));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      for (final (label, state) in [
        (
          'AP.3',
          _loaded(
            offerings: _offerings(longNames: true),
            subject: _subject(name: _longProgramme),
          ),
        ),
        (
          'AP.4',
          _loaded(
            offerings: _offerings(longNames: true),
            subject: _subject(name: _longProgramme),
            picked: {1, 2, 3, 4, 5},
            showAll: true,
          ),
        ),
      ]) {
        testWidgets('$label: no overflow in ${locale.languageCode}', (
          tester,
        ) async {
          await pumpPick(
            tester,
            state,
            status: ConnectivityStatus.offline,
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );
          expectNoOverflow(tester);
          expect(_row(1), findsOneWidget);
        });
      }
    }
  });

  group('PTS 2: states', () {
    testWidgets('AP.3: the programme, how many offer it, the first 5 rows '
        'with "Show 8 more", "Your pick" on the start, Done with the count '
        '(US1 #1, #2)', (tester) async {
      await pumpPick(tester, _loaded());
      expect(find.text(_en.applyPickTitle), findsOneWidget);
      expect(find.text(ltr('Diploma in Accounting')), findsOneWidget);
      expect(
        find.text(
          '${_en.applyOfferCount(13)} ${_en.applyPickHint}',
        ),
        findsOneWidget,
      );
      for (var id = 1; id <= 5; id++) {
        expect(_row(id), findsOneWidget);
      }
      expect(_row(6), findsNothing);
      expect(find.textContaining(_en.applyShowMore(8)), findsOneWidget);
      expect(
        find.descendant(of: _row(1), matching: find.text(_en.applyYourPick)),
        findsOneWidget,
      );
      expect(find.text(_en.applyYourPick), findsOneWidget);
      expect(find.text(_en.applyDoneSelected(2)), findsOneWidget);
      expect(find.byType(OfferingsLimitNote), findsNothing);
      final rows = tester.widgetList<AppCheckboxRow>(
        find.byType(AppCheckboxRow),
      );
      expect(
        [for (final r in rows) r.checked],
        [
          true,
          true,
          false,
          false,
          false,
        ],
      );
      expect(rows.every((r) => r.onChanged != null), isTrue);
    });

    testWidgets('AP.4: at 5 the note shows, the short hint, and only the '
        'ticked rows can change (US1 #3)', (tester) async {
      await pumpPick(
        tester,
        _loaded(picked: {1, 2, 3, 4, 6}, showAll: true),
      );
      expect(find.byType(OfferingsLimitNote), findsOneWidget);
      expect(find.textContaining(_en.applyLimitTitle), findsOneWidget);
      expect(
        find.text('${_en.applyOfferCount(13)} ${_en.applyPickHintShort}'),
        findsOneWidget,
      );
      final rows = {
        for (final r in tester.widgetList<AppCheckboxRow>(
          find.byType(AppCheckboxRow),
        ))
          (r.key! as ValueKey<int>).value: r,
      };
      expect(rows[5]!.onChanged, isNull);
      expect(rows[6]!.onChanged, isNotNull);
      expect(rows[13]!.onChanged, isNull);
      expect(find.text(_en.applyDoneSelected(5)), findsOneWidget);

      await tester.tap(_row(5), warnIfMissed: false);
      verifyNever(() => cubit.toggle(any()));
    });

    testWidgets('only one university offers it: that one, and the note '
        '(US1 #4)', (tester) async {
      await pumpPick(
        tester,
        _loaded(offerings: _offerings(count: 1), picked: {1}),
      );
      expect(
        find.text('${_en.applyOfferCount(1)} ${_en.applyPickHint}'),
        findsOneWidget,
      );
      expect(find.textContaining(_en.applyNoOtherTitle), findsOneWidget);
      expect(
        find.textContaining(_en.applyNoOtherBody(isolate('University 1'))),
        findsOneWidget,
      );
      expect(find.textContaining(_en.applyShowMore(1)), findsNothing);
    });

    testWidgets('loading: the programme, then placeholders announced once', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpPick(
        tester,
        PickUniversitiesState(subject: _subject(), startUniversityId: 1),
        settle: false,
      );
      expect(find.text(ltr('Diploma in Accounting')), findsOneWidget);
      expect(find.byType(AppSkeletonCard), findsNWidgets(3));
      expect(
        find.bySemanticsLabel(_en.applyOfferingsLoading),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(_en.loadingLabel), findsNothing);
      semantics.dispose();
    });

    testWidgets('error: its title and body; Try again searches again', (
      tester,
    ) async {
      await pumpPick(
        tester,
        PickUniversitiesState(
          status: PickUniversitiesStatus.failure,
          subject: _subject(),
          startUniversityId: 1,
          failure: const Failure.server(statusCode: 500),
        ),
      );
      expect(find.text(_en.applyOfferingsErrorTitle), findsOneWidget);
      expect(find.text(_en.applyOfferingsErrorBody), findsOneWidget);
      await tester.tap(find.text(_en.catalogueTryAgain));
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('offline: its body and the banner; Try again searches again', (
      tester,
    ) async {
      await pumpPick(
        tester,
        PickUniversitiesState(
          status: PickUniversitiesStatus.offline,
          subject: _subject(),
          startUniversityId: 1,
        ),
        status: ConnectivityStatus.offline,
      );
      expect(find.text(_en.applyOfferingsOfflineBody), findsOneWidget);
      expect(find.byType(OfflineBanner), findsOneWidget);
      await tester.tap(find.text(_en.catalogueTryAgain));
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('every state in Arabic, at 360 x 640 @1.3', (tester) async {
      for (final state in [
        _loaded(),
        PickUniversitiesState(subject: _subject(), startUniversityId: 1),
        PickUniversitiesState(
          status: PickUniversitiesStatus.failure,
          subject: _subject(),
          startUniversityId: 1,
        ),
        PickUniversitiesState(
          status: PickUniversitiesStatus.offline,
          subject: _subject(),
          startUniversityId: 1,
        ),
      ]) {
        await pumpPick(
          tester,
          state,
          locale: const Locale('ar'),
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
          settle: false,
        );
        expectNoOverflow(tester, reason: '${state.status}');
      }
    });
  });

  group('the rows', () {
    testWidgets('"{country} · {fee} / year"; another spelling of the '
        'programme takes the place; a missing part is left out', (
      tester,
    ) async {
      await pumpPick(
        tester,
        _loaded(
          offerings: [
            ApplySamples.offering(1, programme: _subject()),
            ApplySamples.offering(
              2,
              programme: ApplySamples.programme(
                universityId: 2,
                name: 'Diploma In Accounting',
                fee: '2550',
              ),
            ),
            ApplySamples.offering(
              3,
              location: null,
              programme: ApplySamples.programme(universityId: 3, fee: '1900'),
            ),
            ApplySamples.offering(
              4,
              programme: ApplySamples.programme(universityId: 4, fee: null),
            ),
            ApplySamples.offering(
              5,
              location: null,
              programme: ApplySamples.programme(universityId: 5, fee: null),
            ),
          ],
        ),
      );
      AppCheckboxRow row(int id) => tester.widget<AppCheckboxRow>(_row(id));
      expect(row(1).subtitle, _en.applyOfferingLine('Malaysia', ltr('5800')));
      expect(
        row(2).subtitle,
        _en.applyOfferingLine(ltr('Diploma In Accounting'), ltr('2550')),
      );
      expect(row(3).subtitle, _en.programmeFeePerYear(ltr('1900')));
      expect(row(4).subtitle, 'Malaysia');
      expect(row(5).subtitle, isNull);
    });

    testWidgets('a tap ticks or unticks through the cubit; "Show more" '
        'shows the rest', (tester) async {
      final offerings = _offerings();
      await pumpPick(tester, _loaded(offerings: offerings));
      await tester.tap(_row(3));
      verify(() => cubit.toggle(offerings[2])).called(1);
      await tester.tap(_row(1));
      verify(() => cubit.toggle(offerings[0])).called(1);
      await tester.tap(find.textContaining(_en.applyShowMore(8)));
      verify(() => cubit.showMore()).called(1);
    });

    testWidgets('screen readers hear a checkbox with the name, the line and '
        'the tag; targets are at least 48', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPick(tester, _loaded());
      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('University 1')).first,
      );
      expect(node.label, contains(_en.applyYourPick));
      expect(
        node,
        containsSemantics(hasCheckedState: true, isChecked: true),
      );
      expectMinTapTarget(tester, find.byType(AppCheckboxRow));
      expect(
        tester.getSize(find.byType(AppActionBar)).height,
        greaterThanOrEqualTo(AppSizes.minTapTarget),
      );
      semantics.dispose();
    });

    testWidgets('a long programme name and RTL still fit; the box sits at '
        'the start edge in Arabic', (tester) async {
      await pumpPick(tester, _loaded(), locale: const Locale('ar'));
      final row = tester.getRect(_row(1));
      final tag = tester.getRect(
        find.descendant(of: _row(1), matching: find.text('اختيارك')),
      );
      expect(tag.left, lessThan(row.center.dx));
    });
  });

  group('leaving', () {
    testWidgets('Done tells the cubit, then returns to the programme', (
      tester,
    ) async {
      await pumpPick(tester, _loaded());
      await tester.tap(find.text(_en.applyDoneSelected(2)));
      await tester.pumpAndSettle();
      verify(() => cubit.done()).called(1);
      expect(find.text('at /explore/programme/1'), findsOneWidget);
    });

    testWidgets('back does the same', (tester) async {
      await pumpPick(tester, _loaded());
      await tester.tap(find.bySemanticsLabel(_en.actionBack).first);
      await tester.pumpAndSettle();
      verify(() => cubit.done()).called(1);
      expect(find.text('at /explore/programme/1'), findsOneWidget);
    });

    testWidgets('opened alone (a link): Done goes to Explore', (tester) async {
      await pumpPick(tester, _loaded(), alone: true);
      await tester.tap(find.text(_en.applyDoneSelected(2)));
      await tester.pumpAndSettle();
      expect(find.text('at /explore'), findsOneWidget);
    });
  });
}
