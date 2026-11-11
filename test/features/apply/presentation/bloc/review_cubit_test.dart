import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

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
  programmeId: 29,
  programmeName: 'Diploma in Accounting',
  universityIds: const [1, 2, 3],
);

void main() {
  late SelectionRepositoryImpl repository;
  late MockSubmitApplicationUseCase submit;
  late MockFindMissingUniversitiesUseCase findMissing;
  late MockGetProgrammeLabelsUseCase getLabels;
  late MockFindOfferingsUseCase findOfferings;

  setUpAll(() {
    registerFallbackValue(_expected);
    registerFallbackValue(<Offering>[]);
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
    when(getLabels.call).thenAnswer((_) async => _labels);
    when(() => findOfferings.cached(any())).thenReturn(null);
    when(
      () => findOfferings(any()),
    ).thenAnswer((_) async => const Left(Failure.network()));
    when(() => submit(any())).thenAnswer(
      (_) async => Right(
        ApplicationSent(applicationId: 'a', universityIds: const [1, 2, 3]),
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
    );
    addTearDown(cubit.close);
    return cubit;
  }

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

  group('send (FR-014)', () {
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

    test('the server rejects only the universities: AP.11', () async {
      when(() => submit(any())).thenAnswer(
        (_) async => const Left(
          Failure.validation(
            fieldErrors: {
              'universityIds': ['…'],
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
        expect(cubit.state.notice?.count, 1);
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
        expect(cubit.state.notice?.count, 3);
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
