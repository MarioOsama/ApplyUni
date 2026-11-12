// A programme's details (P.1, P.10, P.5 and not found; spec 005 US5, T054)
// against the page test standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/about_section.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/every_programme_link.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/fee_card.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_tiles.dart';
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
import '../../../auth/auth_samples.dart';
import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

/// About 600 characters, as long as a real description might run.
final String _longDescription = List.filled(
  7,
  'This diploma builds a working base in financial accounting and tax.',
).join(' ');

final Uri _programmeImage = Uri.parse(
  'https://abeereducation.com/storage/programs_images/23.jpg',
);
final Uri _universityPhoto = Uri.parse(
  'https://abeereducation.com/storage/apu.jpg',
);

/// P.10: every part filled.
Programme _full({String name = 'Diploma in Accounting', Uri? imageUrl}) =>
    Programme(
      id: 23,
      name: name,
      university: const UniversityRef(id: 1, name: 'جامعة APU'),
      level: const LevelRef(id: 6, name: 'Diploma'),
      departmentId: 173,
      departmentName: 'ACCOUNTING, BANKING, FINANCE',
      duration: const DurationYears(2),
      studyMode: 'Full-time',
      intakes: 'March, July, September, November',
      fee: '5800',
      scholarship: const Scholarship(percentage: 30),
      description: _longDescription,
      imageUrl: imageUrl,
    );

/// P.1 with none of the fee, the tiles and the description.
const Programme _bare = Programme(
  id: 23,
  name: 'Diploma in Law',
  university: UniversityRef(id: 1, name: 'جامعة APU'),
  level: LevelRef(id: 6, name: 'Diploma'),
  departmentId: 999,
  departmentName: 'LAW',
);

University _apu({String? photo}) => University(
  id: 1,
  name: 'جامعة APU',
  country: 'Malaysia',
  location: 'Kuala Lumpur',
  photoUrl: photo == null ? null : Uri.parse(photo),
);

ProgrammeDetailsState _loaded({
  Programme? programme,
  University? university,
  bool unlisted = false,
  List<Level> levels = const [
    CatalogueSamples.diploma,
    CatalogueSamples.bachelor,
  ],
}) => ProgrammeDetailsState(
  status: CatalogueStatus.success,
  programme: programme ?? _full(),
  university: unlisted ? null : university ?? _apu(),
  levels: levels,
  fields: const [CatalogueSamples.accounting],
);

void main() {
  late MockProgrammeDetailsCubit cubit;
  late MockConnectivityCubit connectivity;
  late GoRouter router;

  setUp(() {
    cubit = MockProgrammeDetailsCubit();
    connectivity = MockConnectivityCubit();
    when(() => cubit.retry()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
  });

  /// Pumps P.1 at `/explore/programme/23?level=6` over a stand-in
  /// Explore, with stand-ins for the pages it opens (they show their
  /// location).
  Future<void> pumpDetails(
    WidgetTester tester,
    ProgrammeDetailsState state, {
    ConnectivityStatus status = ConnectivityStatus.online,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    bool signedIn = false,
    CatalogueSlots Function(Widget page)? slots,
  }) async {
    whenListen(
      cubit,
      const Stream<ProgrammeDetailsState>.empty(),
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
      initialLocation: AppRoutes.explorePath,
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: location,
          routes: [
            GoRoute(
              path: 'university/:id',
              builder: location,
              routes: [GoRoute(path: 'programmes', builder: location)],
            ),
            GoRoute(
              path: 'programme/:id',
              builder: (_, route) => MultiBlocProvider(
                providers: [
                  BlocProvider<ProgrammeDetailsCubit>.value(value: cubit),
                  BlocProvider<ConnectivityCubit>.value(value: connectivity),
                ],
                child: Builder(
                  builder: (_) {
                    final page = ProgrammeDetailsPage(
                      levelId: int.tryParse(
                        route.uri.queryParameters[AppRoutes.levelQuery] ?? '',
                      ),
                    );
                    return slots?.call(page) ?? page;
                  },
                ),
              ),
            ),
          ],
        ),
        GoRoute(path: AppRoutes.signInPath, builder: location),
        GoRoute(path: AppRoutes.signUpPath, builder: location),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      locale: locale,
      size: size,
      textScale: textScale,
      settle: false,
      authState: signedIn
          ? const AuthState.authenticated(student: sampleStudent)
          : const AuthState.guest(),
    );
    unawaited(router.push(AppRoutes.programmeLocation(23, levelId: 6)));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  // Scrolls P.1 to its end.
  Future<void> toEnd(WidgetTester tester) async {
    await tester.drag(find.byType(ListView), const Offset(0, -4000));
    await tester.pumpAndSettle();
  }

  Finder apply() => find.widgetWithText(AppButton, _en.programmeApply);

  ImageProvider? heroPhoto(WidgetTester tester) =>
      tester.widget<AppAppBar>(find.byType(AppAppBar)).photo;

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no exception in ${locale.languageCode}', (tester) async {
        await pumpDetails(
          tester,
          _loaded(
            programme: _full(
              name:
                  'Bachelor of Science (Honours) in Accounting and Finance '
                  'with a Specialism in Forensic Accounting',
            ),
            university: const University(
              id: 1,
              name: CatalogueSamples.longestUniversityName,
              location: 'Kuala Lumpur, Wilayah Persekutuan, Malaysia',
            ),
          ).copyWith(refreshFailure: const Failure.timeout()),
          status: ConnectivityStatus.offline,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expect(tester.takeException(), isNull);
        expectNoOverflow(tester);
        expect(find.byType(AppUniversityHeader), findsOneWidget);
        // Scrolled to the end, still nothing overflows.
        await tester.drag(find.byType(ListView), const Offset(0, -4000));
        await tester.pumpAndSettle();
        expectNoOverflow(tester);
      });
    }
  });

  group('PTS 2: states', () {
    testWidgets('loading (P.5): the hero with back over the placeholders, '
        'the bar without its heart, announced once', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpDetails(tester, const ProgrammeDetailsState(), settle: false);

      expect(find.bySemanticsLabel(_en.actionBack), findsOneWidget);
      expect(find.byType(ProgrammeDetailsSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel(_en.loadingLabel), findsOneWidget);
      expect(find.byIcon(AppIcons.heart), findsNothing);
      expect(apply(), findsNothing);
      semantics.dispose();
    });

    testWidgets('P.10 with every part, in the export order', (tester) async {
      await pumpDetails(tester, _loaded());

      expect(find.text(isolate('جامعة APU')), findsOneWidget);
      expect(find.text(isolate('Kuala Lumpur')), findsOneWidget);
      expect(find.byIcon(AppIcons.chevronRight), findsWidgets);
      expect(find.text('Diploma'), findsOneWidget);
      expect(find.text('Accounting, banking, finance'), findsOneWidget);
      expect(find.text(isolate('Diploma in Accounting')), findsOneWidget);
      expect(find.byType(FeeCard), findsOneWidget);
      expect(find.text('30% scholarship'), findsOneWidget);
      expect(find.byType(AppStatTile), findsNWidgets(4));
      expect(find.byType(AboutSection), findsOneWidget);
      expect(find.byType(AppBanner), findsOneWidget);
      expect(find.byType(EveryProgrammeLink), findsOneWidget);
      expect(apply(), findsOneWidget);
      expect(find.text(_en.programmeApplyHint), findsOneWidget);
      expect(find.byIcon(AppIcons.heart), findsNothing);

      // In order down the page.
      final tops = [
        find.byType(AppUniversityHeader),
        find.byType(AppChip).first,
        find.byType(FeeCard),
        find.byType(ProgrammeTiles),
        find.byType(AboutSection),
        find.byType(AppBanner),
        find.byType(EveryProgrammeLink),
      ].map((f) => tester.getRect(f).top).toList();
      for (var i = 1; i < tops.length; i++) {
        expect(tops[i], greaterThan(tops[i - 1]));
      }
    });

    testWidgets('P.1 with none of the four: the header, tags, name, the '
        'note and the link only', (tester) async {
      await pumpDetails(tester, _loaded(programme: _bare));

      expect(find.byType(FeeCard), findsNothing);
      expect(find.byType(ProgrammeTiles), findsNothing);
      expect(find.byType(AboutSection), findsNothing);
      expect(find.byType(AppStatTile), findsNothing);
      // The field isn't in the overview: the department's own name.
      expect(find.text('Law'), findsOneWidget);
      expect(find.byType(AppBanner), findsOneWidget);
      expect(find.byType(EveryProgrammeLink), findsOneWidget);
    });

    testWidgets('the level tag in Arabic from the overview; before it '
        'arrives, the name the programme carries', (tester) async {
      await pumpDetails(tester, _loaded(), locale: const Locale('ar'));
      expect(find.text('دبلومه'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpDetails(
        tester,
        _loaded(levels: const []),
        locale: const Locale('ar'),
      );
      expect(find.text('Diploma'), findsOneWidget);
    });

    testWidgets('the hero: the programme image, else the university photo, '
        'else the placeholder', (tester) async {
      await pumpDetails(
        tester,
        _loaded(
          programme: _full(imageUrl: _programmeImage),
          university: _apu(photo: _universityPhoto.toString()),
        ),
      );
      expect(heroPhoto(tester), NetworkImage(_programmeImage.toString()));

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpDetails(
        tester,
        _loaded(university: _apu(photo: _universityPhoto.toString())),
      );
      expect(heroPhoto(tester), NetworkImage(_universityPhoto.toString()));

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpDetails(tester, _loaded());
      expect(heroPhoto(tester), isNull);
    });

    testWidgets('an unlisted university: the name only, no logo image, no '
        'place, no chevron, and a tap opens nothing', (tester) async {
      await pumpDetails(tester, _loaded(unlisted: true));

      final header = tester.widget<AppUniversityHeader>(
        find.byType(AppUniversityHeader),
      );
      expect(header.name, isolate('جامعة APU'));
      expect(header.logo, isNull);
      expect(header.place, isNull);
      expect(header.onTap, isNull);
      expect(
        find.descendant(
          of: find.byType(AppUniversityHeader),
          matching: find.byIcon(AppIcons.chevronRight),
        ),
        findsNothing,
      );
      // On the name itself: nothing is tappable, so nothing opens.
      await tester.tap(find.text(isolate('جامعة APU')));
      await tester.pumpAndSettle();
      expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
    });

    testWidgets('at the end of the scroll the bar covers nothing (FR-021) and '
        'the status bar has its white band', (
      tester,
    ) async {
      await pumpDetails(tester, _loaded());
      await tester.drag(find.byType(ListView), const Offset(0, -4000));
      await tester.pumpAndSettle();
      final link = tester.getRect(find.byType(EveryProgrammeLink));
      final bar = tester.getRect(find.byType(AppActionBar));
      expect(link.bottom, lessThanOrEqualTo(bar.top));
      expect(bar.bottom, ComponentLayout.designSize.height);
      // The hero is gone: the status bar's white band shows.
      final band = tester.widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(AppHeroStatusBand),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(band.opacity, 1);
    });

    testWidgets('not found: "Programme" over the state', (tester) async {
      await pumpDetails(
        tester,
        const ProgrammeDetailsState(status: CatalogueStatus.notFound),
      );
      expect(find.text(_en.programmeLabel), findsOneWidget);
      expect(find.byType(NotFoundView), findsOneWidget);
      expect(find.text(_en.programmeNotFoundTitle), findsOneWidget);
      expect(apply(), findsNothing);
    });

    testWidgets('a programme gone on refresh: not found, not the details', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        _loaded().copyWith(status: CatalogueStatus.notFound),
      );
      expect(find.byType(NotFoundView), findsOneWidget);
      expect(find.byType(FeeCard), findsNothing);
    });

    testWidgets('offline with nothing shown: its copy, Try again retries '
        'once', (tester) async {
      await pumpDetails(
        tester,
        const ProgrammeDetailsState(
          status: CatalogueStatus.offline,
          failure: Failure.network(),
        ),
        status: ConnectivityStatus.offline,
      );
      expect(find.text(_en.programmeLabel), findsOneWidget);
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.programmeOfflineBody), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      await tester.pump();
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('offline with the programme cached: the banner over it', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        _loaded(),
        status: ConnectivityStatus.offline,
      );
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(FeeCard), findsOneWidget);
    });

    testWidgets('error: its copy, no raw server text, Try again retries '
        'once', (tester) async {
      await pumpDetails(
        tester,
        const ProgrammeDetailsState(
          status: CatalogueStatus.failure,
          failure: Failure.server(statusCode: 500, message: 'raw text'),
        ),
      );
      expect(find.text(_en.programmeLabel), findsOneWidget);
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text(_en.programmeLoadErrorBody), findsOneWidget);
      expect(find.textContaining('raw text'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, _en.catalogueTryAgain));
      await tester.pump();
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('a failed pull shows its error line over the content', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        _loaded().copyWith(refreshFailure: const Failure.timeout()),
      );
      // The error line and the counsellor note.
      expect(find.byType(AppBanner), findsNWidgets(2));
      expect(find.byType(FeeCard), findsOneWidget);
    });

    testWidgets('a pull reloads and keeps the content', (tester) async {
      final done = Completer<void>();
      when(() => cubit.refresh()).thenAnswer((_) => done.future);
      await pumpDetails(tester, _loaded());

      await tester.fling(
        find.byType(AppUniversityHeader),
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      verify(() => cubit.refresh()).called(1);

      done.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.byType(FeeCard), findsOneWidget);
    });

    testWidgets('a pull on the error state reloads', (tester) async {
      await pumpDetails(
        tester,
        const ProgrammeDetailsState(
          status: CatalogueStatus.failure,
          failure: Failure.timeout(),
        ),
      );
      await tester.fling(
        find.byType(AppErrorState),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      verify(() => cubit.refresh()).called(1);
    });
  });

  group('navigation', () {
    testWidgets('a listed university opens U.7 at the level P.1 got', (
      tester,
    ) async {
      await pumpDetails(tester, _loaded());
      await tester.tap(find.byType(AppUniversityHeader));
      await tester.pumpAndSettle();
      expect(
        find.text('at ${AppRoutes.universityLocation(1, levelId: 6)}'),
        findsOneWidget,
      );
    });

    testWidgets('"See every programme" opens P.2 at the level P.1 got', (
      tester,
    ) async {
      await pumpDetails(tester, _loaded());
      await toEnd(tester);
      await tester.tap(find.byType(EveryProgrammeLink));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'at ${AppRoutes.universityProgrammesLocation(1, levelId: 6)}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('without slots Apply does nothing (P.6 is gone)', (
      tester,
    ) async {
      await pumpDetails(tester, _loaded(), signedIn: true);
      await tester.tap(apply());
      await tester.pumpAndSettle();
      expect(find.byType(ProgrammeDetailsPage), findsOneWidget);
      expect(find.byType(AppAccountPromptSheet), findsNothing);
      // Nothing was pushed over it: no stand-in page is on screen.
      expect(find.textContaining(RegExp('^at /')), findsNothing);
    });
  });

  group('catalogue slots (spec 006, routing-and-slots §2)', () {
    const heroKey = Key('hero-action');
    const leadingKey = Key('bar-leading');
    const overlayKey = Key('overlay');

    CatalogueSlots Function(Widget page) widgets({
      List<int>? opened,
    }) =>
        (page) => CatalogueSlots(
          programmeHeroAction: (_, programme) => SizedBox.square(
            key: heroKey,
            dimension: 48,
            child: Text('${programme.id}'),
          ),
          programmeBarLeading: (_, programme) =>
              const SizedBox.square(key: leadingKey, dimension: 48),
          bottomOverlay: (_) => const SizedBox(key: overlayKey, height: 40),
          onProgrammeOpened: (_, programme) => opened?.add(programme.id),
          child: page,
        );

    testWidgets('the hero action sits in the hero, the leading button '
        'before Apply, the overlay above the bar', (tester) async {
      await pumpDetails(tester, _loaded(), slots: widgets());

      expect(
        find.descendant(
          of: find.byType(AppAppBar),
          matching: find.byKey(heroKey),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byKey(heroKey), matching: find.text('23')),
        findsOneWidget,
      );
      final bar = find.byType(AppActionBar);
      expect(
        find.descendant(of: bar, matching: find.byKey(leadingKey)),
        findsOneWidget,
      );
      final leading = tester.getRect(find.byKey(leadingKey));
      final button = tester.getRect(apply());
      expect(leading.right, lessThanOrEqualTo(button.left));
      expect(
        tester.getRect(find.byKey(overlayKey)).bottom,
        lessThanOrEqualTo(tester.getRect(bar).top),
      );
      expectNoOverflow(tester);
    });

    testWidgets("the overlay sees no bottom inset: P.1's action bar below "
        'it pads the inset once', (tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPadding);
      final seen = <double>[];
      await pumpDetails(
        tester,
        _loaded(),
        slots: (page) => CatalogueSlots(
          bottomOverlay: (_) => Builder(
            builder: (context) {
              seen.add(MediaQuery.paddingOf(context).bottom);
              return const SizedBox(key: overlayKey, height: 40);
            },
          ),
          child: page,
        ),
      );
      expect(seen, isNotEmpty);
      expect(seen.toSet(), {0.0});
      expect(
        tester.getRect(find.byType(AppActionBar)).bottom,
        ComponentLayout.designSize.height,
      );
    });

    for (final (name, size, scale) in [
      ('402 × 874', ComponentLayout.designSize, 1.0),
      ('360 × 640 @1.3', ComponentLayout.smallSize, 1.3),
    ]) {
      testWidgets('a floating message sits above the action bar, covering '
          'nothing of it ($name)', (tester) async {
        await pumpDetails(
          tester,
          _loaded(),
          size: size,
          textScale: scale,
          slots: widgets(),
        );
        showAppSnackbar(
          tester.element(find.byType(ProgrammeDetailsPage)),
          message: _en.savedAdded,
          tone: AppSnackbarTone.done,
          actionLabel: _en.savedView,
          onAction: () {},
        );
        await tester.pumpAndSettle();

        final message = tester.getRect(find.byType(SnackBar));
        // The bar is the overlay and the Apply bar together: the message
        // clears both.
        final overlay = tester.getRect(find.byKey(overlayKey));
        expect(find.text(_en.savedAdded), findsOneWidget);
        expect(message.bottom, lessThanOrEqualTo(overlay.top));
        expect(
          message.bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(AppActionBar)).top),
        );
        expectNoOverflow(tester);
      });
    }

    testWidgets('the overlay shows while loading and on the framed states', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        const ProgrammeDetailsState(),
        settle: false,
        slots: widgets(),
      );
      expect(find.byKey(overlayKey), findsOneWidget);
      expect(find.byKey(heroKey), findsNothing);

      await pumpDetails(
        tester,
        const ProgrammeDetailsState(status: CatalogueStatus.notFound),
        slots: widgets(),
      );
      expect(find.byKey(overlayKey), findsOneWidget);
    });

    testWidgets('onProgrammeOpened is called once, after the programme '
        'loads', (tester) async {
      final opened = <int>[];
      await pumpDetails(tester, _loaded(), slots: widgets(opened: opened));
      await toEnd(tester);
      await tester.pump();
      expect(opened, [23]);
    });

    testWidgets('Apply runs onApply with the programme; a double tap while it '
        'runs starts it once', (tester) async {
      final calls = <int>[];
      var running = Completer<void>();
      await pumpDetails(
        tester,
        _loaded(),
        slots: (page) => CatalogueSlots(
          onApply: (_, programme) {
            calls.add(programme.id);
            return running.future;
          },
          child: page,
        ),
      );
      await tester.tap(apply());
      await tester.tap(apply(), warnIfMissed: false);
      await tester.pump();
      expect(calls, [23]);

      running.complete();
      await tester.pump();
      running = Completer<void>()..complete();
      await tester.tap(apply());
      await tester.pump();
      expect(calls, [23, 23]);
    });
  });

  group('back', () {
    for (final (name, state) in [
      ('P.1', _loaded()),
      (
        'not found',
        const ProgrammeDetailsState(status: CatalogueStatus.notFound),
      ),
    ]) {
      testWidgets('back on $name returns to Explore', (tester) async {
        await pumpDetails(tester, state);
        await tester.tap(find.bySemanticsLabel(_en.actionBack));
        await tester.pumpAndSettle();
        expect(find.text('at ${AppRoutes.explorePath}'), findsOneWidget);
      });
    }
  });

  group('PTS 3: semantics', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('every control labelled, 48 x 48 targets '
          '(${locale.languageCode})', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpDetails(tester, _loaded(), locale: locale);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        final name = isolate('Diploma in Accounting');
        expect(
          tester.getSemantics(find.text(name)),
          matchesSemantics(label: name, isHeader: true),
        );
        final l10n = locale.languageCode == 'ar' ? _ar : _en;
        expect(find.text(l10n.programmeApply), findsOneWidget);
        semantics.dispose();
      });
    }
  });

  testWidgets('PTS 4: a bare programme at an unlisted university leaves no '
      'empty label, "null" or lone separator', (tester) async {
    await pumpDetails(
      tester,
      _loaded(programme: _bare, unlisted: true, levels: const []),
    );
    expect(find.textContaining('null'), findsNothing);
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
    expect(texts.where((t) => t.trim().isEmpty), isEmpty);
    // No text starts or ends on a separator (the bar's caption has one
    // in its middle).
    expect(
      texts.where((t) => t.trim().startsWith('·') || t.trim().endsWith('·')),
      isEmpty,
    );
  });
}
