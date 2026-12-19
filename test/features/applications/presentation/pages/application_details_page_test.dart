// One application's details (MA.2, MA.7; spec 007 US2, T031) against the
// page test standard (tasks.md, PTS), over a real ApplicationDetailsCubit
// whose use cases are mocked.
import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/application_details_page.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_details_skeleton.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_labels_text.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applied_university_row.dart';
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

ApplicationSummary _summary({
  int universities = 3,
  String? programmeName = 'Diploma in Accounting',
  String? firstUniversity,
}) => ApplicationsSamples.application(
  id: 25,
  universityCount: universities,
  programmeName: programmeName,
  firstUniversity: firstUniversity,
);

Either<Failure, ApplicationLookup> _found(ApplicationSummary summary) =>
    Right(ApplicationFound(ApplicationDetails(summary: summary)));

// One row per university: the catalogue knows the first two.
List<UniversityRowInfo> _rows(int count, {String? firstName}) => [
  for (var i = 0; i < count; i++)
    UniversityRowInfo(
      name: i == 0 && firstName != null ? firstName : 'APU $i',
      fee: i == 2 ? null : '${5800 - i * 1000}\$',
      opensDetails: i < 2,
    ),
];

Finder _text(String text) => find.text(text);

void main() {
  late MockGetApplicationUseCase getApplication;
  late MockGetApplicationLabelsUseCase getLabels;
  late MockGetUniversityRowsUseCase getRows;
  late MockGetConnectivityStatusUseCase getConnectivity;
  late ApplicationDetailsCubit cubit;
  late List<int> opened;
  var wentToApplications = 0;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetApplicationParams(1));
    registerFallbackValue(const GetApplicationLabelsParams(departmentId: 1));
    registerFallbackValue(const GetUniversityRowsParams([]));
  });

  setUp(() {
    getApplication = MockGetApplicationUseCase();
    getLabels = MockGetApplicationLabelsUseCase();
    getRows = MockGetUniversityRowsUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => getLabels(any()),
    ).thenAnswer((_) async => const Right(ApplicationsSamples.accounting));
    when(
      () => getRows(any()),
    ).thenAnswer((_) async => Right(_rows(3)));
    opened = [];
    wentToApplications = 0;
    addTearDown(() => cubit.close());
  });

  void answer(Either<Failure, ApplicationLookup> result) =>
      when(() => getApplication(any())).thenAnswer((_) async => result);

  Future<void> pumpPage(
    WidgetTester tester, {
    String? id = '25',
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    ConnectivityStatus connection = ConnectivityStatus.online,
  }) {
    // Built in the test body, so its futures live in the test's zone.
    cubit = ApplicationDetailsCubit(
      getApplication: getApplication,
      getLabels: getLabels,
      getRows: getRows,
      getConnectivity: getConnectivity,
    );
    unawaited(cubit.load(id));
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: connection),
    );
    return tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider<ApplicationDetailsCubit>.value(value: cubit),
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
        ],
        child: ApplicationDetailsPage(
          onOpenUniversity: opened.add,
          onGoToApplications: () => wentToApplications++,
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
      settle: settle,
    );
  }

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final states = <String, Either<Failure, ApplicationLookup>>{
        'loaded': _found(
          _summary(
            universities: 5,
            programmeName: ApplicationsSamples.longProgramme,
            firstUniversity: ApplicationsSamples.longUniversity,
          ),
        ),
        'not found': const Right(ApplicationNotFound()),
        'error': const Left(_server),
        'offline': const Left(Failure.network()),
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
          when(() => getRows(any())).thenAnswer(
            (_) async => Right(
              _rows(5, firstName: ApplicationsSamples.longUniversity),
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
        when(() => getApplication(any())).thenAnswer(
          (_) => Completer<Either<Failure, ApplicationLookup>>().future,
        );
        await pumpPage(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
          settle: false,
        );
        expectNoOverflow(tester);
        expect(find.byType(ApplicationDetailsSkeleton), findsOneWidget);
      });
    }
  });

  group('MA.2: the application', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      testWidgets('programme card, universities and note in $code', (
        tester,
      ) async {
        answer(_found(_summary()));
        await pumpPage(tester, locale: locale);
        final l10n = _l10n(locale);

        expect(_text(l10n.applicationsDetailTitle), findsOneWidget);
        expect(_text(ltr('Diploma in Accounting')), findsOneWidget);
        expect(
          _text(ApplicationsSamples.accounting.lineFor(locale)!),
          findsOneWidget,
        );
        expect(
          _text(
            l10n.applicationsDetailSentOn(
              locale.languageCode == 'ar'
                  ? '12 أكتوبر 2026'
                  : '12 October 2026',
            ),
          ),
          findsOneWidget,
        );
        expect(_text(l10n.applicationsSentTo(3)), findsOneWidget);
        expect(find.byType(AppliedUniversityRow), findsNWidgets(3));
        for (var i = 0; i < 3; i++) {
          expect(_text(isolate('APU $i')), findsOneWidget);
        }
        expect(find.byType(AppBanner), findsOneWidget);
        expect(_text(l10n.applicationsNextSteps), findsOneWidget);
        expect(find.byIcon(AppIcons.calendar), findsOneWidget);
      });
    }

    testWidgets('the field and level come in after the card', (tester) async {
      answer(_found(_summary()));
      final labels = Completer<Either<Failure, ApplicationLabels>>();
      when(() => getLabels(any())).thenAnswer((_) => labels.future);
      await pumpPage(tester);
      final line = ApplicationsSamples.accounting.lineFor(const Locale('en'))!;
      expect(_text(ltr('Diploma in Accounting')), findsOneWidget);
      expect(_text(line), findsNothing);

      labels.complete(const Right(ApplicationsSamples.accounting));
      await tester.pumpAndSettle();
      expect(_text(line), findsOneWidget);
    });

    testWidgets('labels that found nothing leave the line out', (tester) async {
      answer(_found(_summary()));
      when(
        () => getLabels(any()),
      ).thenAnswer((_) async => const Right(ApplicationLabels.none));
      await pumpPage(tester);
      expect(_text(ltr('Diploma in Accounting')), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
    });

    testWidgets('a missing programme name reads Unavailable', (tester) async {
      answer(_found(_summary(programmeName: null)));
      await pumpPage(tester);
      expect(_text(_en.applicationsUnavailable), findsOneWidget);
    });

    testWidgets('a missing university name reads Unavailable', (tester) async {
      answer(
        Right(
          ApplicationFound(
            ApplicationDetails(
              summary: ApplicationSummary(
                id: 25,
                departmentId: 7,
                sentOn: DateTime(2026, 10, 12),
                programmeName: 'Diploma',
                firstProgrammeId: 900,
                universities: const [
                  AppliedUniversity(universityId: 1, programmeId: 900),
                ],
              ),
            ),
          ),
        ),
      );
      when(() => getRows(any())).thenAnswer(
        (_) async => const Right([UniversityRowInfo(opensDetails: false)]),
      );
      await pumpPage(tester);
      // Programme names are not Unavailable here; only the university is.
      expect(_text(isolate(_en.applicationsUnavailable)), findsOneWidget);
    });

    testWidgets('before the rows arrive: the own names of the application, no '
        'chevron and no tap', (tester) async {
      answer(_found(_summary()));
      final rows = Completer<Either<Failure, List<UniversityRowInfo>>>();
      when(() => getRows(any())).thenAnswer((_) => rows.future);
      await pumpPage(tester);

      expect(_text(isolate('APU 0')), findsOneWidget);
      expect(find.byIcon(AppIcons.chevronRight), findsNothing);
      expect(find.textContaining('year'), findsNothing);
      await tester.tap(find.byType(AppliedUniversityRow).first);
      expect(opened, isEmpty);

      rows.complete(Right(_rows(3)));
      await tester.pumpAndSettle();
      expect(find.byIcon(AppIcons.chevronRight), findsNWidgets(2));
    });

    testWidgets('a university the catalogue lacks has no chevron and no tap', (
      tester,
    ) async {
      answer(_found(_summary()));
      await pumpPage(tester);
      // The third row: opensDetails false.
      expect(find.byIcon(AppIcons.chevronRight), findsNWidgets(2));
      await tester.tap(find.byType(AppliedUniversityRow).at(2));
      expect(opened, isEmpty);
    });

    testWidgets('a chevron row opens its university with its id', (
      tester,
    ) async {
      answer(_found(_summary()));
      await pumpPage(tester);
      await tester.tap(find.byType(AppliedUniversityRow).at(1));
      expect(opened, [101]);
      await tester.tap(find.byType(AppliedUniversityRow).first);
      expect(opened, [101, 100]);
    });

    testWidgets('the fee line shows only when the fee is known', (
      tester,
    ) async {
      answer(_found(_summary()));
      await pumpPage(tester);
      // Rows 0 and 1 have a fee; row 2 has none.
      expect(find.textContaining('year'), findsNWidgets(2));
      expect(_text(_en.programmeFeePerYear(ltr(r'5800$'))), findsOneWidget);
      expect(_text(_en.programmeFeePerYear(ltr(r'4800$'))), findsOneWidget);
    });

    testWidgets('the fee is an LTR isolate in Arabic', (tester) async {
      answer(_found(_summary()));
      await pumpPage(tester, locale: const Locale('ar'));
      expect(
        _text(_ar.programmeFeePerYear(ltr(r'5800$'))),
        findsOneWidget,
      );
    });

    testWidgets('an opening row is announced as "Open {name}"', (tester) async {
      final handle = tester.ensureSemantics();
      answer(_found(_summary()));
      await pumpPage(tester);
      expect(
        find.bySemanticsLabel(_en.applicationsOpenUniversity('APU 0')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(_en.applicationsOpenUniversity('APU 2')),
        findsNothing,
      );
      handle.dispose();
    });

    testWidgets('no "Your details", name, phone or status anywhere', (
      tester,
    ) async {
      answer(_found(_summary()));
      await pumpPage(tester);
      final all = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data ?? '')
          .join(' ')
          .toLowerCase();
      for (final word in [
        'your details',
        'full name',
        'phone',
        'status',
        'pending',
        'in review',
        'approved',
        'rejected',
      ]) {
        expect(all, isNot(contains(word)), reason: word);
      }
      expect(find.byType(AppStatusChip), findsNothing);
      expect(find.byType(AppProgressSegments), findsNothing);
    });

    testWidgets('no universities: no heading and no card, the note stays', (
      tester,
    ) async {
      answer(_found(_summary(universities: 0)));
      await pumpPage(tester);
      expect(find.byType(AppListCard), findsNothing);
      expect(find.byType(AppliedUniversityRow), findsNothing);
      expect(find.textContaining('Sent to'), findsNothing);
      expect(_text(_en.applicationsNextSteps), findsOneWidget);
      verifyNever(() => getRows(any()));
    });

    testWidgets('one university reads "Sent to 1 university"', (tester) async {
      answer(_found(_summary(universities: 1)));
      when(() => getRows(any())).thenAnswer((_) async => Right(_rows(1)));
      await pumpPage(tester);
      expect(_text(_en.applicationsSentTo(1)), findsOneWidget);
    });
  });

  group('loading', () {
    testWidgets('the bar and placeholders, announced once', (tester) async {
      when(() => getApplication(any())).thenAnswer(
        (_) => Completer<Either<Failure, ApplicationLookup>>().future,
      );
      final handle = tester.ensureSemantics();
      await pumpPage(tester, settle: false);

      expect(_text(_en.applicationsDetailTitle), findsOneWidget);
      expect(find.byType(ApplicationDetailsSkeleton), findsOneWidget);
      expect(find.byType(AppliedUniversityRow), findsNothing);
      expect(
        find.bySemanticsLabel(_en.applicationsDetailLoading),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('MA.7: not found', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('the message and its button in ${locale.languageCode}', (
        tester,
      ) async {
        answer(const Right(ApplicationNotFound()));
        await pumpPage(tester, locale: locale);
        final l10n = _l10n(locale);

        expect(_text(l10n.applicationsDetailTitle), findsOneWidget);
        expect(_text(l10n.applicationsNotFoundTitle), findsOneWidget);
        expect(_text(l10n.applicationsNotFoundBody), findsOneWidget);
        expect(find.byIcon(AppIcons.fileSearch), findsOneWidget);
        expect(_text(l10n.applicationsTryAgain), findsNothing);
        await tester.tap(_text(l10n.applicationsGoToApplications));
        expect(wentToApplications, 1);
      });
    }

    testWidgets('an invalid id is MA.7 with no request', (tester) async {
      await pumpPage(tester, id: 'abc');
      expect(_text(_en.applicationsNotFoundTitle), findsOneWidget);
      verifyNever(() => getApplication(any()));
    });
  });

  group('error and offline', () {
    testWidgets('error says so, is not MA.7, and Try again reads again', (
      tester,
    ) async {
      answer(const Left(_server));
      await pumpPage(tester);
      expect(_text(_en.applicationsErrorTitle), findsOneWidget);
      expect(_text(_en.applicationsErrorBody), findsOneWidget);
      expect(_text(_en.applicationsNotFoundTitle), findsNothing);
      expect(_text(_en.applicationsGoToApplications), findsNothing);
      verify(() => getApplication(any())).called(1);

      answer(_found(_summary()));
      await tester.tap(_text(_en.applicationsTryAgain));
      await tester.pumpAndSettle();
      verify(() => getApplication(const GetApplicationParams(25))).called(1);
      expect(find.byType(AppliedUniversityRow), findsNWidgets(3));
    });

    testWidgets('offline says so, is not MA.7, and Try again reads again', (
      tester,
    ) async {
      answer(const Left(Failure.network()));
      await pumpPage(tester, locale: const Locale('ar'));
      expect(_text(_ar.applicationsOfflineTitle), findsOneWidget);
      expect(_text(_ar.applicationsOfflineBody), findsOneWidget);
      expect(_text(_ar.applicationsNotFoundTitle), findsNothing);

      answer(_found(_summary()));
      await tester.tap(_text(_ar.applicationsTryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(AppliedUniversityRow), findsNWidgets(3));
    });

    testWidgets('a phone that is offline shows the bar over the content', (
      tester,
    ) async {
      answer(_found(_summary()));
      await pumpPage(tester, connection: ConnectivityStatus.offline);
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(_text(_en.offlineBanner), findsOneWidget);
      expect(find.byType(AppliedUniversityRow), findsNWidgets(3));
    });

    testWidgets('online there is no bar', (tester) async {
      answer(_found(_summary()));
      await pumpPage(tester);
      expect(_text(_en.offlineBanner), findsNothing);
    });
  });

  group('back', () {
    testWidgets('with nothing to go back to it goes to Applications', (
      tester,
    ) async {
      answer(_found(_summary()));
      await pumpPage(tester);
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      expect(wentToApplications, 1);
    });

    testWidgets('opened over another page it pops', (tester) async {
      answer(_found(_summary()));
      cubit = ApplicationDetailsCubit(
        getApplication: getApplication,
        getLabels: getLabels,
        getRows: getRows,
        getConnectivity: getConnectivity,
      );
      unawaited(cubit.load('25'));
      final connectivity = MockConnectivityCubit();
      whenListen(
        connectivity,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(),
      );
      await tester.pumpApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MultiBlocProvider(
                  providers: [
                    BlocProvider<ApplicationDetailsCubit>.value(value: cubit),
                    BlocProvider<ConnectivityCubit>.value(value: connectivity),
                  ],
                  child: ApplicationDetailsPage(
                    onOpenUniversity: opened.add,
                    onGoToApplications: () => wentToApplications++,
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationDetailsPage), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationDetailsPage), findsNothing);
      expect(wentToApplications, 0);
    });
  });

  group('audit: tap targets and labels at 360 x 640 @1.3', () {
    final states = <String, Either<Failure, ApplicationLookup>>{
      'loaded': _found(_summary(universities: 5)),
      'not found': const Right(ApplicationNotFound()),
      'error': const Left(_server),
      'offline': const Left(Failure.network()),
    };
    for (final locale in ComponentLayout.locales) {
      for (final MapEntry(key: name, value: result) in states.entries) {
        testWidgets('$name in ${locale.languageCode}', (tester) async {
          final semantics = tester.ensureSemantics();
          try {
            answer(result);
            when(
              () => getRows(any()),
            ).thenAnswer((_) async => Right(_rows(5)));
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
  });
}
