// Review (AP.9 – AP.12; spec 006 US4, T047) against the page test standard
// (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_sheet.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/step_counter_expect.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';
import '../selection_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const _draft = ApplicationDraft(
  ownerUserId: 'user-1',
  fullName: 'Layla Al-Sayed',
  phoneDigits: '1012345678',
);

Finder _button(String label) => find.widgetWithText(AppButton, label);

Finder _editLinks() => find.byType(AppTextLink);

void main() {
  late SelectionHarness harness;
  late MockSubmitApplicationUseCase submit;
  late MockFindMissingUniversitiesUseCase findMissing;
  late MockFindOfferingsUseCase findOfferings;
  late MockCheckDuplicatesUseCase checkDuplicates;
  late MockFindArrivedApplicationUseCase findArrived;
  late List<Set<ApplyField>?> toForm;
  late List<SentApplication> sent;
  late int universitiesEdits;
  late int gone;
  late int documentsOpened;

  setUpAll(() {
    registerFallbackValue(
      ApplyParams(
        fullName: 'x',
        phoneE164: '+20',
        departmentId: 1,
        countryCode: 'EG',
        items: const [ApplyItem(programmeId: 1, universityId: 1)],
      ),
    );
    registerFallbackValue(<Offering>[]);
    registerFallbackValue(sampleSelection());
    registerFallbackValue(<String>{});
    registerFallbackValue(
      FindOfferingsParams(
        subject: ApplySamples.programme(),
        startUniversityId: 1,
      ),
    );
  });

  setUp(() {
    harness = SelectionHarness();
    harness.repository
      ..start(
        sampleSelection(),
      )
      ..saveDraft(_draft);
    submit = MockSubmitApplicationUseCase();
    findMissing = MockFindMissingUniversitiesUseCase();
    findOfferings = MockFindOfferingsUseCase();
    when(() => findOfferings.cached(any())).thenReturn(const []);
    checkDuplicates = MockCheckDuplicatesUseCase();
    when(
      () => checkDuplicates(any()),
    ).thenAnswer((_) async => DuplicateCheck.unchecked);
    findArrived = MockFindArrivedApplicationUseCase();
    when(() => submit(any())).thenAnswer(
      (_) async => Right(
        ApplicationSent(applicationId: 1, universityIds: const [1, 2, 3]),
      ),
    );
    toForm = [];
    sent = [];
    universitiesEdits = 0;
    gone = 0;
    documentsOpened = 0;
  });

  tearDown(() => harness.dispose());

  Future<ReviewCubit> pumpReview(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    String owner = 'user-1',
    GetDocumentsStatusUseCase? documents,
    Future<void> Function()? openDocuments,
  }) async {
    final repository = harness.repository;
    final getLabels = MockGetProgrammeLabelsUseCase();
    when(getLabels.call).thenAnswer((_) async => ProgrammeLabels.none);
    final cubit = ReviewCubit(
      ownerUserId: owner,
      watchSelection: WatchSelectionUseCase(repository),
      getDraft: GetApplicationDraftUseCase(repository),
      submitApplication: submit,
      clearSelection: ClearSelectionUseCase(repository),
      removeUniversity: RemoveUniversityUseCase(repository),
      findMissing: findMissing,
      getLabels: getLabels,
      findOfferings: findOfferings,
      refreshSelection: RefreshSelectionUseCase(repository),
      checkDuplicates: checkDuplicates,
      findArrived: findArrived,
      getProgramme: programmeStillListed(),
      loadCountries: ApplySamples.loadCountries(),
      getDocumentsStatus: documents ?? documentsComplete(),
    );
    addTearDown(cubit.close);
    await cubit.init();
    await harness.pump(
      tester,
      (_) => BlocProvider<ReviewCubit>.value(
        value: cubit,
        child: ReviewPage(
          onToForm: toForm.add,
          onEditUniversities: () => universitiesEdits++,
          onSent: sent.add,
          onSelectionGone: () => gone++,
          onOpenDocuments: openDocuments ?? () async => documentsOpened++,
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
    return cubit;
  }

  testWidgets('AP.9: "Review", step 2 / 2, the programme, the universities '
      'with their fees, the details as they will be sent, the note and '
      '"Send to 3 universities" (FR-013)', (tester) async {
    await pumpReview(tester);
    expect(find.text(_en.applyReviewTitle), findsOneWidget);
    expect(find.text(_en.stepCounterLtr(2, 2)), findsOneWidget);
    expect(find.text(_en.applyProgrammeHeading), findsOneWidget);
    expect(find.text(ltr('Diploma in Accounting')), findsOneWidget);
    expect(find.text(_en.applyUniversitiesCount(3)), findsOneWidget);
    for (var id = 1; id <= 3; id++) {
      expect(find.text(isolate('University $id')), findsOneWidget);
    }
    expect(find.text(_en.programmeFeePerYear(ltr('5800'))), findsNWidgets(3));
    expect(find.text(isolate('Layla Al-Sayed')), findsOneWidget);
    expect(find.text(ltr('+20 10 12345678')), findsOneWidget);
    expect(find.text(_en.applyNextSteps), findsOneWidget);
    expect(_button(_en.applySendTo(3)), findsOneWidget);
    expect(_editLinks(), findsNWidgets(3));
    expect(find.byType(AppBanner), findsNothing);
    expectMinTapTarget(tester, find.byType(AppButton));
  });

  testWidgets('AP.10: while sending, Send shows loading and a second tap '
      'sends nothing; every Edit, back and the system back are locked '
      '(FR-014)', (tester) async {
    final reply = Completer<Either<Failure, ApplyOutcome>>();
    when(() => submit(any())).thenAnswer((_) => reply.future);
    await pumpReview(tester);
    final send = _button(_en.applySendTo(3));
    await tester.tap(send);
    await tester.pump();
    await tester.tap(send, warnIfMissed: false);
    await tester.pump();
    verify(() => submit(any())).called(1);
    expect(tester.widget<AppButton>(send).isLoading, isTrue);
    for (final link in tester.widgetList<AppTextLink>(_editLinks())) {
      expect(link.onTap, isNull);
    }
    expect(
      tester.widget<PopScope<Object?>>(find.byType(PopScope)).canPop,
      isFalse,
    );
    await tester.tap(
      find.bySemanticsLabel(_en.actionBack),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(toForm, isEmpty);
    reply.complete(const Right(NotSentOffline()));
    await tester.pumpAndSettle();
  });

  testWidgets('sent: leaves for AP.13 with the programme and the '
      'universities, once (FR-015)', (tester) async {
    await pumpReview(tester);
    await tester.tap(_button(_en.applySendTo(3)));
    // Not settled: the button spins until the route leaves, which the
    // stand-in callback doesn't do.
    await tester.pump();
    await tester.pump();
    expect(sent, hasLength(1));
    expect(sent.single.programmeName, 'Diploma in Accounting');
    expect(sent.single.universities, hasLength(3));
    expect(gone, 0);
    expect(harness.repository.current, isNull);
  });

  testWidgets('AP.11: the send failed: the banner, everything kept, and Try '
      'again sends again', (tester) async {
    when(
      () => submit(any()),
    ).thenAnswer((_) async => const Left(Failure.timeout()));
    await pumpReview(tester);
    await tester.tap(_button(_en.applySendTo(3)));
    await tester.pumpAndSettle();
    expect(find.text(_en.applySendFailedTitle), findsOneWidget);
    expect(find.text(_en.applySendFailedBody), findsOneWidget);
    expect(find.text(_en.applyUniversitiesCount(3)), findsOneWidget);
    expect(_editLinks(), findsNWidgets(3));
    await tester.tap(_button(_en.applyTryAgain));
    await tester.pumpAndSettle();
    verify(() => submit(any())).called(2);
  });

  testWidgets('AP.12: offline: its banner and Try again; nothing sent', (
    tester,
  ) async {
    when(
      () => submit(any()),
    ).thenAnswer((_) async => const Right(NotSentOffline()));
    await pumpReview(tester);
    await tester.tap(_button(_en.applySendTo(3)));
    await tester.pumpAndSettle();
    expect(find.text(_en.applyOffline), findsOneWidget);
    expect(find.text(_en.applySendFailedTitle), findsNothing);
    expect(_button(_en.applyTryAgain), findsOneWidget);
    expect(harness.repository.current?.count, 3);
  });

  testWidgets('the server rejects the phone: back to the form with it '
      '(FR-016)', (tester) async {
    when(() => submit(any())).thenAnswer(
      (_) async => const Left(
        Failure.validation(
          fieldErrors: {
            'Phone': ['The Phone field is required.'],
          },
        ),
      ),
    );
    await pumpReview(tester);
    await tester.tap(_button(_en.applySendTo(3)));
    await tester.pumpAndSettle();
    expect(toForm, [
      {ApplyField.phone},
    ]);
  });

  group('universities gone (FR-034)', () {
    setUp(() {
      when(
        () => submit(any()),
      ).thenAnswer((_) async => const Right(UniversitiesGone()));
    });

    testWidgets('one: the notice, its row goes, Review stays', (tester) async {
      when(() => findMissing(any())).thenAnswer((_) async => const Right([2]));
      await pumpReview(tester);
      await tester.tap(_button(_en.applySendTo(3)));
      await tester.pumpAndSettle();
      expect(
        find.text(_en.leftCatalogueNotice(ltr('University 2'))),
        findsOneWidget,
      );
      expect(find.text(isolate('University 2')), findsNothing);
      expect(find.text(_en.applyUniversitiesCount(2)), findsOneWidget);
      expect(_button(_en.applySendTo(2)), findsOneWidget);
      expect(gone, 0);
    });

    testWidgets('all: the notice, then back to Explore', (tester) async {
      when(
        () => findMissing(any()),
      ).thenAnswer((_) async => const Right([1, 2, 3]));
      await pumpReview(tester);
      await tester.tap(_button(_en.applySendTo(3)));
      await tester.pumpAndSettle();
      expect(find.text(_en.applyUniversitiesGone(3)), findsOneWidget);
      expect(gone, 1);
    });
  });

  testWidgets("back and the details' Edit go back to the form; the "
      "universities' Edit opens Pick universities", (tester) async {
    await pumpReview(tester);
    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pump();
    expect(toForm, [null]);

    // The page left; a new one for the next taps.
    toForm.clear();
    await pumpReview(tester);
    await tester.tap(
      find.bySemanticsLabel(
        _en.applyEditSection(_en.applyUniversitiesCount(3)),
      ),
    );
    expect(universitiesEdits, 1);
    await tester.ensureVisible(
      find.bySemanticsLabel(_en.applyEditSection(_en.applyYourDetails)),
    );
    await tester.tap(
      find.bySemanticsLabel(_en.applyEditSection(_en.applyYourDetails)),
    );
    expect(toForm, [null]);
  });

  testWidgets("the programme's Edit opens the selection sheet; its Continue "
      'only closes it, back on Review', (tester) async {
    await pumpReview(tester);
    await tester.tap(
      find.bySemanticsLabel(_en.applyEditSection(_en.applyProgrammeHeading)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SelectionSheet), findsOneWidget);
    await tester.tap(_button(_en.applyContinue(3)));
    await tester.pumpAndSettle();
    expect(find.byType(SelectionSheet), findsNothing);
    expect(find.text(_en.applyReviewTitle), findsOneWidget);
    expect(toForm, isEmpty);
  });

  testWidgets("another student's draft: straight back to the form "
      '(research R5)', (tester) async {
    await pumpReview(tester, owner: 'user-2');
    await tester.pump();
    expect(toForm, [null]);
    verifyNever(() => submit(any()));
  });

  group('PTS 1: a long programme, 5 universities and AP.11 at 360 x 640 '
      '@1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no overflow, and Try again stays on screen in '
          '${locale.languageCode}', (tester) async {
        harness.repository.start(
          sampleSelection(
            count: 5,
            name: 'Management & Science University Shah Alam',
            programme: ApplySamples.programme(name: longProgramme),
          ),
        );
        when(
          () => submit(any()),
        ).thenAnswer((_) async => const Left(Failure.server(statusCode: 500)));
        await pumpReview(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        final l10n = locale.languageCode == 'ar' ? _ar : _en;
        await tester.tap(_button(l10n.applySendTo(5)));
        await tester.pumpAndSettle();
        expectNoOverflow(tester);
        expect(find.text(l10n.applySendFailedTitle), findsOneWidget);
        expect(
          tester.getRect(find.byType(AppButton)).bottom,
          lessThanOrEqualTo(ComponentLayout.smallSize.height),
        );
        expectMinTapTarget(tester, find.byType(AppButton));
      });
    }
  });

  group('US10: the documents notice (FR-023a – FR-023c)', () {
    MockGetDocumentsStatusUseCase statusOf(
      Either<Failure, DocumentsStatus> first,
    ) {
      final getStatus = MockGetDocumentsStatusUseCase();
      when(() => getStatus(any())).thenAnswer((_) async => first);
      return getStatus;
    }

    bool sendEnabled(WidgetTester tester, int count) =>
        tester.widget<AppButton>(_button(_en.applySendTo(count))).onPressed !=
        null;

    testWidgets('incomplete: the notice names both documents, Send is '
        'disabled and nothing goes out', (tester) async {
      await pumpReview(
        tester,
        documents: statusOf(const Right(DocumentsStatus(complete: false))),
      );
      expect(find.text(_en.applyDocumentsMissingBoth), findsOneWidget);
      expect(_button(_en.applyDocumentsGo), findsOneWidget);
      expect(sendEnabled(tester, 3), isFalse);
      await tester.tap(_button(_en.applySendTo(3)), warnIfMissed: false);
      await tester.pump();
      verifyNever(() => submit(any()));
    });

    testWidgets('complete: no notice, Send works', (tester) async {
      await pumpReview(tester);
      expect(find.text(_en.applyDocumentsGo), findsNothing);
      expect(sendEnabled(tester, 3), isTrue);
    });

    // Offline on Review: the check failed, so nothing blocks and Send says
    // AP.12 as it always did.
    testWidgets('offline: no notice; Send then shows AP.12', (tester) async {
      when(
        () => submit(any()),
      ).thenAnswer((_) async => const Right(NotSentOffline()));
      await pumpReview(
        tester,
        documents: statusOf(const Left(Failure.network())),
      );
      expect(find.text(_en.applyDocumentsGo), findsNothing);
      expect(sendEnabled(tester, 3), isTrue);
      await tester.tap(_button(_en.applySendTo(3)));
      await tester.pumpAndSettle();
      expect(find.text(_en.applyOffline), findsOneWidget);
      expect(find.text(_en.applyDocumentsGo), findsNothing);
    });

    testWidgets('the server refuses the send for missing documents: the '
        'notice instead of the failure banner, everything kept', (
      tester,
    ) async {
      when(() => submit(any())).thenAnswer(
        (_) async => Right(DocumentsMissing(const {DocumentType.attachment})),
      );
      await pumpReview(tester);
      await tester.tap(_button(_en.applySendTo(3)));
      await tester.pumpAndSettle();
      expect(find.text(_en.applyDocumentsMissingAttachment), findsOneWidget);
      expect(find.text(_en.applySendFailedTitle), findsNothing);
      expect(find.text(_en.applyOffline), findsNothing);
      expect(sendEnabled(tester, 3), isFalse);
      expect(find.text(_en.applyUniversitiesCount(3)), findsOneWidget);
      expect(harness.repository.current?.count, 3);
      expect(harness.repository.draft, _draft);
    });

    testWidgets('"Go to My documents" is awaited, then the documents are '
        'checked again, from the server; the notice goes and Send '
        'works', (tester) async {
      final getStatus = statusOf(
        const Right(DocumentsStatus(complete: false)),
      );
      final closed = Completer<void>();
      await pumpReview(
        tester,
        documents: getStatus,
        openDocuments: () {
          documentsOpened++;
          return closed.future;
        },
      );
      clearInteractions(getStatus);
      await tester.tap(_button(_en.applyDocumentsGo));
      await tester.pump();
      expect(documentsOpened, 1);
      // A second tap while My documents is open opens nothing more.
      await tester.tap(_button(_en.applyDocumentsGo));
      await tester.pump();
      expect(documentsOpened, 1);
      // Not before it closes.
      verifyNever(() => getStatus(any()));

      when(
        () => getStatus(any()),
      ).thenAnswer((_) async => const Right(DocumentsStatus(complete: true)));
      closed.complete();
      await tester.pumpAndSettle();
      verify(
        () => getStatus(const GetDocumentsStatusParams(refresh: true)),
      ).called(1);
      expect(find.text(_en.applyDocumentsGo), findsNothing);
      expect(sendEnabled(tester, 3), isTrue);
      await tester.tap(_button(_en.applySendTo(3)));
      // Not settled: the button spins until the route leaves.
      await tester.pump();
      await tester.pump();
      verify(() => submit(any())).called(1);
      expect(sent, hasLength(1));
    });

    testWidgets('back from My documents with one still missing: the notice '
        'narrows to it', (tester) async {
      final getStatus = statusOf(
        const Right(DocumentsStatus(complete: false)),
      );
      await pumpReview(tester, documents: getStatus);
      expect(find.text(_en.applyDocumentsMissingBoth), findsOneWidget);
      when(() => getStatus(any())).thenAnswer(
        (_) async => const Right(
          DocumentsStatus(
            complete: false,
            passport: StoredDocument(
              id: 1,
              type: DocumentType.passport,
              fileName: 'p.pdf',
              kind: FileKind.pdf,
            ),
          ),
        ),
      );
      await tester.tap(_button(_en.applyDocumentsGo));
      await tester.pumpAndSettle();
      expect(find.text(_en.applyDocumentsMissingBoth), findsNothing);
      expect(find.text(_en.applyDocumentsMissingAttachment), findsOneWidget);
    });

    for (final locale in ComponentLayout.locales) {
      testWidgets('360 x 640 @1.3, ${locale.languageCode}: no overflow, the '
          'button is a 48 tap target and in reach', (tester) async {
        await pumpReview(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
          documents: statusOf(const Right(DocumentsStatus(complete: false))),
        );
        final l10n = locale.languageCode == 'ar' ? _ar : _en;
        expectNoOverflow(tester);
        expect(find.text(l10n.applyDocumentsMissingBoth), findsOneWidget);
        expectMinTapTarget(tester, _button(l10n.applyDocumentsGo));
      });
    }
  });

  group('US5: the duplicate warning (FR-017)', () {
    // The student applied to APU before; APU and MAHSA are picked now.
    const applied = DuplicateCheck(
      alreadyApplied: {1},
      checked: true,
      seenRecordIds: {1},
    );

    Selection apuAndMahsa() {
      final base = sampleSelection(count: 2);
      return Selection(
        subject: base.subject,
        startUniversityId: 1,
        universities: [
          ApplySamples.offering(1, name: 'APU'),
          ApplySamples.offering(2, name: 'MAHSA'),
        ],
      );
    }

    Finder tag() => find.text(_en.applyAlreadyAppliedTag);
    Finder notice() =>
        find.text(_en.applyAlreadyAppliedNotice(1, isolate('APU')));

    setUp(() {
      harness.repository.start(apuAndMahsa());
      when(
        () => checkDuplicates(any()),
      ).thenAnswer((_) async => applied);
    });

    testWidgets('APU shows the tag and the notice names it; MAHSA has '
        'neither; Send stays enabled', (tester) async {
      await pumpReview(tester);
      expect(tag(), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey(1)),
          matching: tag(),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey(2)),
          matching: tag(),
        ),
        findsNothing,
      );
      expect(notice(), findsOneWidget);
      expect(
        tester.widget<AppButton>(_button(_en.applySendTo(2))).onPressed,
        isNotNull,
      );
    });

    testWidgets('the notice sits above the sections, under the send-failed '
        'banner', (tester) async {
      when(
        () => submit(any()),
      ).thenAnswer((_) async => const Left(Failure.server(statusCode: 500)));
      await pumpReview(tester);
      await tester.tap(_button(_en.applySendTo(2)));
      await tester.pumpAndSettle();
      final banner = tester.getRect(find.byType(AppBanner).first).bottom;
      final note = tester.getRect(find.byType(AppBanner).last);
      expect(find.byType(AppBanner), findsNWidgets(2));
      expect(note.top, greaterThan(banner));
      expect(
        note.bottom,
        lessThan(tester.getRect(find.text(_en.applyProgrammeHeading)).top),
      );
    });

    testWidgets('send anyway: the application goes as it is', (tester) async {
      await pumpReview(tester);
      await tester.tap(_button(_en.applySendTo(2)));
      await tester.pump();
      await tester.pump();
      verify(
        () => submit(
          any(
            that: isA<ApplyParams>().having(
              (p) => [for (final i in p.items) i.universityId],
              'universities',
              [1, 2],
            ),
          ),
        ),
      ).called(1);
      expect(sent, hasLength(1));
    });

    testWidgets('removing APU takes the tag and the notice with it', (
      tester,
    ) async {
      await pumpReview(tester);
      harness.repository.remove(1);
      await tester.pumpAndSettle();
      expect(tag(), findsNothing);
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('a university added from Edit afterwards gets the tag too', (
      tester,
    ) async {
      when(() => checkDuplicates(any())).thenAnswer(
        (_) async => const DuplicateCheck(
          alreadyApplied: {1, 3},
          checked: true,
          seenRecordIds: {},
        ),
      );
      await pumpReview(tester);
      expect(tag(), findsOneWidget);
      harness.repository.toggle(ApplySamples.offering(3, name: 'Taylor'));
      await tester.pumpAndSettle();
      expect(tag(), findsNWidgets(2));
      expect(
        find.descendant(of: find.byKey(const ValueKey(3)), matching: tag()),
        findsOneWidget,
      );
      expect(
        find.text(
          _en.applyAlreadyAppliedNotice(
            2,
            '${isolate('APU')}, ${isolate('Taylor')}',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the check did not finish: no tag, no notice, Send works', (
      tester,
    ) async {
      when(
        () => checkDuplicates(any()),
      ).thenAnswer((_) async => DuplicateCheck.unchecked);
      await pumpReview(tester);
      expect(tag(), findsNothing);
      expect(find.byType(AppBanner), findsNothing);
      await tester.tap(_button(_en.applySendTo(2)));
      await tester.pump();
      await tester.pump();
      expect(sent, hasLength(1));
    });

    for (final locale in ComponentLayout.locales) {
      testWidgets('PTS 1: 5 universities, 2 marked, at 360 x 640 @1.3 in '
          '${locale.languageCode}', (tester) async {
        harness.repository.start(
          sampleSelection(
            count: 5,
            name: 'Management & Science University Shah Alam',
          ),
        );
        when(() => checkDuplicates(any())).thenAnswer(
          (_) async => const DuplicateCheck(
            alreadyApplied: {1, 3},
            checked: true,
            seenRecordIds: {},
          ),
        );
        await pumpReview(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        final l10n = locale.languageCode == 'ar' ? _ar : _en;
        expectNoOverflow(tester);
        expect(find.text(l10n.applyAlreadyAppliedTag), findsNWidgets(2));
        expect(find.byType(AppBanner), findsOneWidget);
      });
    }
  });

  testWidgets('ar: back at the right, the step at the left', (tester) async {
    await pumpReview(tester, locale: const Locale('ar'));
    final back = tester.getCenter(find.bySemanticsLabel(_ar.actionBack)).dx;
    final step = tester.getCenter(find.text(_ar.stepCounterLtr(2, 2))).dx;
    expect(back, greaterThan(step));
  });

  testWidgets('ar: the step reads 2 / 2, with a clean label (T115)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpReview(tester, locale: const Locale('ar'));
    expectCounterDrawnLeftToRight(
      tester,
      find.byType(AppAppBar),
      first: 2,
      second: 2,
    );
    expect(find.bySemanticsLabel('2 / 2'), findsOneWidget);
    handle.dispose();
  });

  group('the Country row (T108, FR-012a, FR-013)', () {
    Finder detailsRow(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_DetailRow',
      ),
    );

    testWidgets("is after the phone and names the phone's country (the "
        'draft follows it) in English', (tester) async {
      await pumpReview(tester);
      expect(find.text(_en.applyCountry), findsOneWidget);
      expect(find.text(isolate('Egypt')), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(_en.applyCountry)).dy,
        greaterThan(tester.getBottomLeft(find.text(_en.applyPhone)).dy),
      );
      // Never the server's name, never a code.
      expect(find.text('EG'), findsNothing);
      expect(find.text('EGYPT'), findsNothing);
    });

    testWidgets('names it in Arabic', (tester) async {
      await pumpReview(tester, locale: const Locale('ar'));
      expect(find.text(_ar.applyCountry), findsOneWidget);
      expect(find.text(isolate('مصر')), findsOneWidget);
    });

    testWidgets('shows the student’s own pick over the phone’s', (
      tester,
    ) async {
      harness.repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla Al-Sayed',
          phoneDigits: '1012345678',
          homeCountryIso: 'SA',
        ),
      );
      await pumpReview(tester);
      expect(find.text(isolate('Saudi Arabia')), findsOneWidget);
      expect(find.text(isolate('Egypt')), findsNothing);
    });

    testWidgets('the code, when the catalogue has no name for it', (
      tester,
    ) async {
      harness.repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla Al-Sayed',
          phoneDigits: '1012345678',
          homeCountryIso: 'RS',
        ),
      );
      await pumpReview(tester);
      expect(find.text(isolate('RS')), findsOneWidget);
    });

    for (final locale in ComponentLayout.locales) {
      testWidgets('a long name wraps without overflow at 360 x 640 @1.3 in '
          '${locale.languageCode}', (tester) async {
        harness.repository.saveDraft(
          const ApplicationDraft(
            ownerUserId: 'user-1',
            fullName: 'Layla Al-Sayed',
            phoneDigits: '1012345678',
            homeCountryIso: 'SA',
          ),
        );
        await pumpReview(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        final l10n = locale.languageCode == 'ar' ? _ar : _en;
        final name = locale.languageCode == 'ar'
            ? 'المملكة العربية السعودية'
            : 'Saudi Arabia';
        await tester.ensureVisible(find.text(isolate(name)));
        await tester.pump();
        expectNoOverflow(tester);
        expect(find.text(l10n.applyCountry), findsOneWidget);
        expect(find.text(isolate(name)), findsOneWidget);
      });
    }

    testWidgets('the details’ Edit goes back to the form, with the country '
        'kept in the draft', (tester) async {
      harness.repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla Al-Sayed',
          phoneDigits: '1012345678',
          homeCountryIso: 'JO',
        ),
      );
      await pumpReview(tester);
      final edit = find.bySemanticsLabel(
        _en.applyEditSection(_en.applyYourDetails),
      );
      await tester.ensureVisible(edit);
      await tester.tap(edit);
      expect(toForm, [null]);
      expect(harness.repository.draft?.homeCountryIso, 'JO');
    });

    testWidgets("the row is the details card's last, and a screen reader "
        'hears its label and name together', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpReview(tester);
      expect(detailsRow(_en.applyCountry), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp('${_en.applyCountry}.*Egypt', dotAll: true),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });
}
