import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_mocks.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';

const _draft = ApplicationDraft(
  ownerUserId: 'user-1',
  fullName: '  Layla Hassan ',
  phoneDigits: '01012345678',
);

const _labels = ProgrammeLabels(
  levels: [Level(id: 6, nameEn: 'Diploma', nameAr: 'دبلومه')],
);

final ApplyParams _expected = ApplyParams(
  fullName: 'Layla Hassan',
  phoneE164: '+201012345678',
  departmentId: 1,
  countryCode: 'EG',
  items: const [
    ApplyItem(programmeId: 29, universityId: 1),
    ApplyItem(programmeId: 102, universityId: 2),
    ApplyItem(programmeId: 103, universityId: 3),
  ],
);

void main() {
  late SelectionRepositoryImpl repository;
  late MockSubmitApplicationUseCase submit;
  late MockFindMissingUniversitiesUseCase findMissing;
  late MockGetProgrammeLabelsUseCase getLabels;
  late MockFindOfferingsUseCase findOfferings;
  late MockCheckDuplicatesUseCase checkDuplicates;
  late MockFindArrivedApplicationUseCase findArrived;
  late MockGetProgrammeUseCase getProgramme;

  setUpAll(() {
    registerFallbackValue(_expected);
    registerFallbackValue(<Offering>[]);
    registerFallbackValue(ApplySamples.selection());
    registerFallbackValue(<String>{});
    registerFallbackValue(const ProgrammeParams(programmeId: 0));
    registerFallbackValue(
      FindOfferingsParams(
        subject: ApplySamples.programme(),
        startUniversityId: 1,
      ),
    );
  });

  setUp(() {
    repository = SelectionRepositoryImpl(SelectionStore())
      ..start(ApplySamples.selection([1, 2, 3]))
      ..saveDraft(_draft);
    submit = MockSubmitApplicationUseCase();
    findMissing = MockFindMissingUniversitiesUseCase();
    getLabels = MockGetProgrammeLabelsUseCase();
    findOfferings = MockFindOfferingsUseCase();
    checkDuplicates = MockCheckDuplicatesUseCase();
    findArrived = MockFindArrivedApplicationUseCase();
    getProgramme = MockGetProgrammeUseCase();
    when(
      () => getProgramme(any()),
    ).thenAnswer(
      (_) async => Right(ProgrammeFound(ApplySamples.programme(), null)),
    );
    when(
      () => checkDuplicates(any()),
    ).thenAnswer((_) async => DuplicateCheck.unchecked);
    when(getLabels.call).thenAnswer((_) async => _labels);
    when(() => findOfferings.cached(any())).thenReturn(null);
    when(
      () => findOfferings(any()),
    ).thenAnswer((_) async => const Left(Failure.network()));
    when(() => submit(any())).thenAnswer(
      (_) async => Right(
        ApplicationSent(applicationId: 1, universityIds: const [1, 2, 3]),
      ),
    );
  });

  ReviewCubit build({String owner = 'user-1'}) {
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
      getProgramme: getProgramme,
      loadCountries: ApplySamples.loadCountries(),
      getDocumentsStatus: documentsComplete(),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  group("the country names (the details' Country row, T108)", () {
    test('init loads them without holding back, and keeps them in the '
        'state', () async {
      final cubit = build();
      expect(cubit.state.countryNames, isNull);
      await cubit.init();
      await pumpEventQueue();
      expect(cubit.state.countryNames?.byIso('EG')?.nameEn, 'Egypt');
    });

    test('a catalogue that fails to load leaves them out', () async {
      final cubit = ReviewCubit(
        ownerUserId: 'user-1',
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
        getProgramme: getProgramme,
        loadCountries: LoadCountriesUseCase(() async => throw StateError('x')),
        getDocumentsStatus: documentsComplete(),
      );
      addTearDown(cubit.close);
      await cubit.init();
      await pumpEventQueue();
      expect(cubit.state.countryNames, isNull);
    });
  });

  group('opens with', () {
    test("the selection and the signed-in student's draft", () {
      final cubit = build();
      expect(cubit.state.selection?.count, 3);
      expect(cubit.state.draft, _draft);
      expect(cubit.state.status, ReviewStatus.ready);
    });

    test("another student's draft: none, so the page goes to the form "
        '(research R5)', () {
      expect(build(owner: 'user-2').state.draft, isNull);
    });

    test('an empty id never matches', () {
      expect(build(owner: '').state.draft, isNull);
    });
  });

  group('init', () {
    test('loads the level and field names', () async {
      final cubit = build();
      await cubit.init();
      expect(cubit.state.labels, _labels);
    });

    test('swaps each university to the record Pick universities found '
        "(T027's note)", () async {
      final better = ApplySamples.offering(
        2,
        programme: ApplySamples.programme(
          id: 900,
          universityId: 2,
          fee: '1900',
        ),
      );
      when(() => findOfferings.cached(any())).thenReturn([better]);
      final cubit = build();
      await cubit.init();
      await pumpEventQueue();
      expect(repository.current?.universities[1].programme.id, 900);
      expect(cubit.state.selection?.universities[1].programme.fee, '1900');
      verifyNever(() => findOfferings(any()));
    });

    test('nothing cached: looks them up; a failure changes nothing', () async {
      final before = repository.current;
      final cubit = build();
      await cubit.init();
      verify(() => findOfferings(any())).called(1);
      expect(repository.current, before);
      expect(cubit.state.status, ReviewStatus.ready);
    });
  });

  group('the programme left the catalogue (FR-034)', () {
    ProgrammeParams params() => const ProgrammeParams(
      programmeId: 29,
      refresh: true,
    );

    blocTest<ReviewCubit, ReviewState>(
      'not found: the notice names the programme, then the selection and '
      'the draft are cleared',
      setUp: () => when(
        () => getProgramme(any()),
      ).thenAnswer((_) async => const Right(ProgrammeNotFound())),
      build: build,
      act: (cubit) => cubit.init(),
      expect: () => [
        // The labels, and the country names.
        isA<ReviewState>().having((s) => s.notice, 'notice', isNull),
        isA<ReviewState>().having((s) => s.notice, 'notice', isNull),
        isA<ReviewState>().having(
          (s) => s.notice,
          'notice',
          isA<ProgrammeLeftNotice>().having(
            (n) => n.name,
            'name',
            'Diploma in Accounting',
          ),
        ),
        isA<ReviewState>()
            .having((s) => s.selection, 'selection', isNull)
            .having((s) => s.notice, 'notice', isA<ProgrammeLeftNotice>()),
      ],
      verify: (cubit) {
        verify(() => getProgramme(params())).called(1);
        expect(repository.current, isNull);
        expect(repository.draft, isNull);
      },
    );

    blocTest<ReviewCubit, ReviewState>(
      'a network failure: the selection is kept and nothing is said',
      setUp: () => when(
        () => getProgramme(any()),
      ).thenAnswer((_) async => const Left(Failure.network())),
      build: build,
      act: (cubit) => cubit.init(),
      verify: (cubit) {
        expect(cubit.state.notice, isNull);
        expect(cubit.state.selection?.count, 3);
        expect(repository.current?.count, 3);
        expect(repository.draft, _draft);
      },
    );

    blocTest<ReviewCubit, ReviewState>(
      'found: nothing changes',
      build: build,
      act: (cubit) => cubit.init(),
      verify: (cubit) {
        verify(() => getProgramme(params())).called(1);
        expect(cubit.state.notice, isNull);
        expect(repository.current?.count, 3);
        expect(repository.draft, _draft);
      },
    );
  });

  group('send (FR-014)', () {
    test(
      "a selection in department 6: the send carries the subject's "
      "department and each university's own programme (research R16)",
      () async {
        ApplyParams? sent;
        when(() => submit(any())).thenAnswer((invocation) async {
          sent = invocation.positionalArguments.first as ApplyParams;
          return Right(
            ApplicationSent(applicationId: 1, universityIds: const [1, 19]),
          );
        });
        final subject = ApplySamples.programme(
          id: 45,
          departmentId: 6,
          levelId: 5,
        );
        final other = ApplySamples.programme(
          id: 77,
          universityId: 19,
          departmentId: 6,
          levelId: 5,
        );
        repository.start(
          Selection(
            subject: subject,
            startUniversityId: 1,
            universities: [
              ApplySamples.offering(1, programme: subject),
              ApplySamples.offering(19, programme: other),
            ],
          ),
        );
        final cubit = build();
        await cubit.send();
        await pumpEventQueue();
        expect(sent?.departmentId, 6);
        expect(sent?.items, const [
          ApplyItem(programmeId: 45, universityId: 1),
          ApplyItem(programmeId: 77, universityId: 19),
        ]);
      },
    );

    test('one application with the programme, every university in order '
        'and the details; then Sent, and the selection and draft are '
        'cleared (FR-015)', () async {
      final cubit = build();
      final states = <ReviewState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.send();
      await pumpEventQueue();
      await sub.cancel();

      verify(() => submit(_expected)).called(1);
      expect(states.first.status, ReviewStatus.sending);
      expect(states.first.isLocked, isTrue);
      expect(cubit.state.status, ReviewStatus.sent);
      expect(cubit.state.sent?.programmeName, 'Diploma in Accounting');
      expect(
        [for (final o in cubit.state.sent!.universities) o.universityId],
        [1, 2, 3],
      );
      expect(repository.current, isNull);
      expect(repository.draft, isNull);
      // The summary stays: the selection's going doesn't wipe it.
      expect(cubit.state.selection, isNotNull);
    });

    test('a second tap while sending makes no second request', () async {
      final reply = Completer<Either<Failure, ApplyOutcome>>();
      when(() => submit(any())).thenAnswer((_) => reply.future);
      final cubit = build();
      final first = cubit.send();
      unawaited(cubit.send());
      await pumpEventQueue();
      expect(cubit.state.status, ReviewStatus.sending);
      reply.complete(const Right(NotSentOffline()));
      await first;
      await cubit.send();
      verify(() => submit(any())).called(2);
    });

    test('offline: AP.12, nothing sent, everything kept', () async {
      when(
        () => submit(any()),
      ).thenAnswer((_) async => const Right(NotSentOffline()));
      final cubit = build();
      await cubit.send();
      expect(cubit.state.status, ReviewStatus.offline);
      expect(repository.current?.count, 3);
      expect(repository.draft, _draft);
    });

    for (final failure in const [
      Failure.timeout(),
      Failure.network(),
      Failure.server(statusCode: 500),
      Failure.unknown(),
    ]) {
      test('$failure: AP.11, everything kept, Try again sends again', () async {
        when(() => submit(any())).thenAnswer((_) async => Left(failure));
        final cubit = build();
        await cubit.send();
        expect(cubit.state.status, ReviewStatus.failed);
        expect(cubit.state.isLocked, isFalse);
        expect(repository.current?.count, 3);
        expect(repository.draft, _draft);
        await cubit.send();
        verify(() => submit(any())).called(2);
      });
    }

    test('the server rejects the phone: back to the form with it marked '
        '(FR-016)', () async {
      when(() => submit(any())).thenAnswer(
        (_) async => const Left(
          Failure.validation(
            fieldErrors: {
              'phone': ['The Phone field is required.'],
            },
          ),
        ),
      );
      final cubit = build();
      await cubit.send();
      expect(cubit.state.backToForm, {ApplyField.phone});
      expect(cubit.state.status, ReviewStatus.ready);
    });

    test('the server rejects the country: back to the form with it marked, '
        'the selection and the draft kept (T109)', () async {
      for (final key in ['country', 'countryCode']) {
        when(() => submit(any())).thenAnswer(
          (_) async => Left(
            Failure.validation(
              fieldErrors: {
                key: const ['Unknown country code.'],
              },
            ),
          ),
        );
        final cubit = build();
        await cubit.send();
        expect(cubit.state.backToForm, {ApplyField.country}, reason: key);
        expect(cubit.state.status, ReviewStatus.ready, reason: key);
        expect(repository.current?.count, 3);
        expect(repository.draft, _draft);
      }
    });

    test('a country and a phone rejected together are both marked', () async {
      when(() => submit(any())).thenAnswer(
        (_) async => const Left(
          Failure.validation(
            fieldErrors: {
              'phone': ['x'],
              'country': ['y'],
            },
          ),
        ),
      );
      final cubit = build();
      await cubit.send();
      expect(cubit.state.backToForm, {ApplyField.phone, ApplyField.country});
    });

    test('a draft with no country at all goes back to the form with the '
        'country, and nothing is sent (T109)', () async {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla Hassan',
          phoneDigits: '1012345678',
          homeCountryIso: ' ',
        ),
      );
      final cubit = build();
      await cubit.send();
      verifyNever(() => submit(any()));
      expect(cubit.state.backToForm, contains(ApplyField.country));
    });

    test('the server rejects only the universities: AP.11 (the app checked '
        'them, so it is the generic send error, not a field)', () async {
      when(() => submit(any())).thenAnswer(
        (_) async => const Left(
          Failure.validation(
            fieldErrors: {
              'universities': ['…'],
            },
          ),
        ),
      );
      final cubit = build();
      await cubit.send();
      expect(cubit.state.status, ReviewStatus.failed);
      expect(cubit.state.backToForm, isNull);
    });

    test(
      'the session ended: back to ready, the router handles Sign in',
      () async {
        when(
          () => submit(any()),
        ).thenAnswer((_) async => const Left(Failure.unauthorized()));
        final cubit = build();
        await cubit.send();
        expect(cubit.state.status, ReviewStatus.ready);
        expect(repository.current, isNotNull);
      },
    );

    test("the submitted params carry the picked country over the phone's "
        '(research R17)', () async {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla Hassan',
          phoneDigits: '1012345678',
          homeCountryIso: 'SA',
        ),
      );
      final cubit = build();
      await cubit.send();
      await pumpEventQueue();
      final sent =
          verify(() => submit(captureAny())).captured.single as ApplyParams;
      expect(sent.countryCode, 'SA');
      expect(sent.phoneE164, '+201012345678');
    });

    test('a draft whose phone is no longer valid: back to the form, nothing '
        'sent', () async {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla',
          phoneDigits: '12',
        ),
      );
      final cubit = build();
      await cubit.send();
      expect(cubit.state.backToForm, {ApplyField.phone});
      verifyNever(() => submit(any()));
    });

    test("no draft of this student's: nothing sent", () async {
      final cubit = build(owner: 'user-2');
      await cubit.send();
      verifyNever(() => submit(any()));
    });
  });

  group('universities gone (FR-034)', () {
    setUp(() {
      when(
        () => submit(any()),
      ).thenAnswer((_) async => const Right(UniversitiesGone()));
    });

    test(
      'the missing ones are removed with the notice; Review stays',
      () async {
        when(
          () => findMissing(any()),
        ).thenAnswer((_) async => const Right([2]));
        final cubit = build();
        await cubit.send();
        await pumpEventQueue();
        expect(cubit.state.status, ReviewStatus.ready);
        expect(
          cubit.state.notice,
          isA<UniversitiesRemovedNotice>()
              .having((n) => n.count, 'count', 1)
              .having((n) => n.names, 'names', ['University 2']),
        );
        expect(
          [for (final o in repository.current!.universities) o.universityId],
          [1, 3],
        );
        expect(cubit.state.selection?.count, 2);
      },
    );

    test(
      'every one missing: the selection ends, the notice still comes',
      () async {
        when(
          () => findMissing(any()),
        ).thenAnswer((_) async => const Right([1, 2, 3]));
        final cubit = build();
        await cubit.send();
        await pumpEventQueue();
        expect(
          cubit.state.notice,
          isA<UniversitiesRemovedNotice>()
              .having((n) => n.count, 'count', 3)
              .having(
                (n) => n.names,
                'names',
                ['University 1', 'University 2', 'University 3'],
              ),
        );
        expect(repository.current, isNull);
        expect(cubit.state.selection, isNull);
      },
    );

    test('none found missing, or the list unreadable: AP.11', () async {
      when(() => findMissing(any())).thenAnswer((_) async => const Right([]));
      final cubit = build();
      await cubit.send();
      expect(cubit.state.status, ReviewStatus.failed);

      when(
        () => findMissing(any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      await cubit.send();
      expect(cubit.state.status, ReviewStatus.failed);
      expect(repository.current?.count, 3);
    });
  });

  group('duplicate warning (FR-017, US5)', () {
    const found = DuplicateCheck(
      alreadyApplied: {2},
      checked: true,
      seenRecordIds: {1},
    );

    void checkGives(DuplicateCheck check) => when(
      () => checkDuplicates(any()),
    ).thenAnswer((_) async => check);

    test('init runs the check and marks what it found', () async {
      checkGives(found);
      final cubit = build();
      await cubit.init();
      verify(() => checkDuplicates(any())).called(1);
      expect(cubit.state.alreadyApplied, {2});
      expect(cubit.state.duplicates, found);
    });

    test('unchecked: no marks, and Send works', () async {
      final cubit = build();
      await cubit.init();
      expect(cubit.state.alreadyApplied, isEmpty);
      await cubit.send();
      expect(cubit.state.status, ReviewStatus.sent);
    });

    test('the check does not hold the others back', () async {
      final slow = Completer<DuplicateCheck>();
      when(() => checkDuplicates(any())).thenAnswer((_) => slow.future);
      final cubit = build();
      final init = cubit.init();
      await pumpEventQueue();
      expect(cubit.state.labels, _labels);
      slow.complete(found);
      await init;
      expect(cubit.state.alreadyApplied, {2});
    });

    test('removing a marked university clears its mark', () async {
      checkGives(found);
      final cubit = build();
      await cubit.init();
      repository.remove(2);
      await pumpEventQueue();
      expect(cubit.state.alreadyApplied, isEmpty);
    });

    test(
      'a university added later is marked too, with no second check',
      () async {
        checkGives(
          const DuplicateCheck(
            alreadyApplied: {1, 2},
            checked: true,
            seenRecordIds: {1},
          ),
        );
        repository.start(ApplySamples.selection([1]));
        final cubit = build();
        await cubit.init();
        expect(cubit.state.alreadyApplied, {1});
        // As Pick universities adds one.
        expect(
          repository.toggle(ApplySamples.offering(2)),
          ToggleOutcome.added,
        );
        await pumpEventQueue();
        expect(cubit.state.alreadyApplied, {1, 2});
        verify(() => checkDuplicates(any())).called(1);
      },
    );

    test('send anyway: the marked university goes with the rest', () async {
      checkGives(found);
      final cubit = build();
      await cubit.init();
      await cubit.send();
      verify(() => submit(_expected)).called(1);
      expect(cubit.state.status, ReviewStatus.sent);
    });

    test('a send that started first drops the check, so the baseline never '
        'holds the send’s own record', () async {
      final slow = Completer<DuplicateCheck>();
      when(() => checkDuplicates(any())).thenAnswer((_) => slow.future);
      final cubit = build();
      final init = cubit.init();
      await cubit.send();
      slow.complete(found);
      await init;
      expect(cubit.state.duplicates, DuplicateCheck.unchecked);
      expect(cubit.state.alreadyApplied, isEmpty);
    });

    test('toString counts the marks and names nothing personal', () async {
      checkGives(found);
      final cubit = build();
      await cubit.init();
      expect('${cubit.state}', contains('alreadyApplied: 1'));
    });
  });

  group('a lost reply (FR-018, US5)', () {
    const baseline = DuplicateCheck(
      alreadyApplied: {},
      checked: true,
      seenRecordIds: {1, 2},
    );

    setUp(() {
      when(
        () => checkDuplicates(any()),
      ).thenAnswer((_) async => baseline);
      when(() => findArrived(any(), any())).thenAnswer((_) async => false);
    });

    Future<ReviewCubit> failedWith(Failure failure) async {
      when(() => submit(any())).thenAnswer((_) async => Left(failure));
      final cubit = build();
      await cubit.init();
      await cubit.send();
      expect(cubit.state.status, ReviewStatus.failed);
      return cubit;
    }

    for (final failure in const [Failure.network(), Failure.timeout()]) {
      test('$failure then Try again: it arrived, so Sent without a second '
          'request', () async {
        final cubit = await failedWith(failure);
        when(() => findArrived(any(), any())).thenAnswer((_) async => true);
        final states = <ReviewState>[];
        final sub = cubit.stream.listen(states.add);
        await cubit.send();
        await pumpEventQueue();
        await sub.cancel();

        verify(() => submit(any())).called(1);
        // The baseline goes through as it is: an older matching record
        // never counts as the send having arrived.
        verify(
          () => findArrived(
            any(that: isA<Selection>().having((s) => s.count, 'count', 3)),
            {1, 2},
          ),
        ).called(1);
        expect(states.first.status, ReviewStatus.sending);
        expect(cubit.state.status, ReviewStatus.sent);
        expect(cubit.state.sent?.programmeName, 'Diploma in Accounting');
        expect(repository.current, isNull);
      });

      test('$failure then Try again: it did not arrive, so it sends '
          'as normal', () async {
        final cubit = await failedWith(failure);
        when(() => submit(any())).thenAnswer(
          (_) async => Right(
            ApplicationSent(applicationId: 1, universityIds: const [1, 2, 3]),
          ),
        );
        await cubit.send();
        verify(() => findArrived(any(), any())).called(1);
        verify(() => submit(any())).called(2);
        expect(cubit.state.status, ReviewStatus.sent);
      });
    }

    test('the flag clears once the check ran: a later failure of another '
        'kind does not look again', () async {
      final cubit = await failedWith(const Failure.network());
      when(
        () => submit(any()),
      ).thenAnswer((_) async => const Left(Failure.server(statusCode: 500)));
      await cubit.send();
      await cubit.send();
      verify(() => findArrived(any(), any())).called(1);
      verify(() => submit(any())).called(3);
    });

    test('no baseline: Try again just sends, without looking', () async {
      when(
        () => checkDuplicates(any()),
      ).thenAnswer((_) async => DuplicateCheck.unchecked);
      final cubit = await failedWith(const Failure.timeout());
      await cubit.send();
      verifyNever(() => findArrived(any(), any()));
      verify(() => submit(any())).called(2);
    });

    test('offline sent nothing: Try again does not look', () async {
      when(
        () => submit(any()),
      ).thenAnswer((_) async => const Right(NotSentOffline()));
      final cubit = build();
      await cubit.init();
      await cubit.send();
      expect(cubit.state.status, ReviewStatus.offline);
      await cubit.send();
      verifyNever(() => findArrived(any(), any()));
      verify(() => submit(any())).called(2);
    });

    test('a server failure is not a lost reply', () async {
      final cubit = await failedWith(const Failure.server(statusCode: 500));
      await cubit.send();
      verifyNever(() => findArrived(any(), any()));
    });

    test('a second tap during the look sends nothing twice', () async {
      final cubit = await failedWith(const Failure.network());
      final look = Completer<bool>();
      when(() => findArrived(any(), any())).thenAnswer((_) => look.future);
      final first = cubit.send();
      unawaited(cubit.send());
      await pumpEventQueue();
      expect(cubit.state.status, ReviewStatus.sending);
      look.complete(false);
      await first;
      verify(() => findArrived(any(), any())).called(1);
      verify(() => submit(any())).called(2);
    });
  });

  test('a change from the sheet shows at once', () async {
    final cubit = build();
    repository.remove(2);
    await pumpEventQueue();
    expect(cubit.state.selection?.count, 2);
  });

  test('toString names nothing personal (FR-033)', () {
    final text = '${build().state}';
    expect(text, isNot(contains('Layla')));
    expect(text, isNot(contains('1012345678')));
  });
}
