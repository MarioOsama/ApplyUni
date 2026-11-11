// Review (AP.9 – AP.12; spec 006 US4, T047) against the page test standard
// (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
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
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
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
  late List<Set<ApplyField>?> toForm;
  late List<SentApplication> sent;
  late int universitiesEdits;
  late int gone;

  setUpAll(() {
    registerFallbackValue(
      ApplyParams(
        fullName: 'x',
        phoneE164: '+20',
        programmeId: 1,
        programmeName: 'x',
        universityIds: const [1],
      ),
    );
    registerFallbackValue(<Offering>[]);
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
    when(() => submit(any())).thenAnswer(
      (_) async => Right(
        ApplicationSent(applicationId: 'a', universityIds: const [1, 2, 3]),
      ),
    );
    toForm = [];
    sent = [];
    universitiesEdits = 0;
    gone = 0;
  });

  tearDown(() => harness.dispose());

  Future<ReviewCubit> pumpReview(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    String owner = 'user-1',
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
    expect(find.text(_en.stepCounter(2, 2)), findsOneWidget);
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
      expect(find.text(_en.applyUniversitiesGone(1)), findsOneWidget);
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

  testWidgets('ar: back at the right, the step at the left', (tester) async {
    await pumpReview(tester, locale: const Locale('ar'));
    final back = tester.getCenter(find.bySemanticsLabel(_ar.actionBack)).dx;
    final step = tester.getCenter(find.text(_ar.stepCounter(2, 2))).dx;
    expect(back, greaterThan(step));
  });
}
