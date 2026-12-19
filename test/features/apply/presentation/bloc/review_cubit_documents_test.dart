// Review's documents step (spec 007 US10, R14; FR-023a, FR-023b, FR-023c).
// Kept apart from review_cubit_test.dart, which is already far past the
// file-size guide.
import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../apply_mocks.dart';
import '../../apply_samples.dart';

const _draft = ApplicationDraft(
  ownerUserId: 'user-1',
  fullName: 'Layla Hassan',
  phoneDigits: '01012345678',
);

const _passport = StoredDocument(
  id: 1,
  type: DocumentType.passport,
  fileName: 'p.pdf',
  kind: FileKind.pdf,
);

const _attachment = StoredDocument(
  id: 2,
  type: DocumentType.attachment,
  fileName: 'a.pdf',
  kind: FileKind.pdf,
);

const _none = DocumentsStatus(complete: false);
const Set<DocumentType> _both = {
  DocumentType.passport,
  DocumentType.attachment,
};

void main() {
  late SelectionRepositoryImpl repository;
  late MockSubmitApplicationUseCase submit;
  late MockGetDocumentsStatusUseCase getStatus;

  setUpAll(() {
    registerFallbackValue(
      ApplyParams(
        fullName: 'x',
        phoneE164: '+201012345678',
        departmentId: 1,
        countryCode: 'EG',
        items: const [ApplyItem(programmeId: 1, universityId: 1)],
      ),
    );
    registerFallbackValue(ApplySamples.selection());
    registerFallbackValue(<Offering>[]);
    registerFallbackValue(<String>{});
    registerFallbackValue(const ProgrammeParams(programmeId: 0));
    registerFallbackValue(const GetDocumentsStatusParams());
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
    getStatus = MockGetDocumentsStatusUseCase();
    when(() => submit(any())).thenAnswer(
      (_) async => Right(
        ApplicationSent(applicationId: 1, universityIds: const [1, 2, 3]),
      ),
    );
    when(
      () => getStatus(any()),
    ).thenAnswer((_) async => const Right(DocumentsStatus(complete: true)));
  });

  ReviewCubit build() {
    final getLabels = MockGetProgrammeLabelsUseCase();
    when(getLabels.call).thenAnswer((_) async => ProgrammeLabels.none);
    final findOfferings = MockFindOfferingsUseCase();
    when(() => findOfferings.cached(any())).thenReturn(null);
    when(
      () => findOfferings(any()),
    ).thenAnswer((_) async => const Left(Failure.network()));
    final checkDuplicates = MockCheckDuplicatesUseCase();
    when(
      () => checkDuplicates(any()),
    ).thenAnswer((_) async => DuplicateCheck.unchecked);
    final cubit = ReviewCubit(
      ownerUserId: 'user-1',
      watchSelection: WatchSelectionUseCase(repository),
      getDraft: GetApplicationDraftUseCase(repository),
      submitApplication: submit,
      clearSelection: ClearSelectionUseCase(repository),
      removeUniversity: RemoveUniversityUseCase(repository),
      findMissing: MockFindMissingUniversitiesUseCase(),
      getLabels: getLabels,
      findOfferings: findOfferings,
      refreshSelection: RefreshSelectionUseCase(repository),
      checkDuplicates: checkDuplicates,
      findArrived: MockFindArrivedApplicationUseCase(),
      getProgramme: programmeStillListed(),
      loadCountries: ApplySamples.loadCountries(),
      getDocumentsStatus: getStatus,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  Future<ReviewCubit> opened() async {
    final cubit = build();
    await cubit.init();
    await pumpEventQueue();
    return cubit;
  }

  GetDocumentsStatusParams params({required bool refresh}) =>
      GetDocumentsStatusParams(refresh: refresh);

  group('init checks the documents (FR-023a)', () {
    test('complete: no notice, Send goes out', () async {
      final cubit = await opened();
      verify(() => getStatus(params(refresh: false))).called(1);
      expect(cubit.state.documentsMissing, isNull);
      expect(cubit.state.needsDocuments, isFalse);
      await cubit.send();
      verify(() => submit(any())).called(1);
    });

    test('incomplete, both empty: the notice names both and Send is '
        'unavailable, with no request', () async {
      when(() => getStatus(any())).thenAnswer((_) async => const Right(_none));
      final cubit = await opened();
      expect(cubit.state.documentsMissing, _both);
      expect(cubit.state.needsDocuments, isTrue);
      expect(cubit.state.status, ReviewStatus.ready);
      await cubit.send();
      verifyNever(() => submit(any()));
      expect(cubit.state.status, ReviewStatus.ready);
    });

    test('incomplete, one empty: names that one', () async {
      when(() => getStatus(any())).thenAnswer(
        (_) async => const Right(
          DocumentsStatus(complete: false, passport: _passport),
        ),
      );
      final cubit = await opened();
      expect(cubit.state.documentsMissing, {DocumentType.attachment});
    });

    test('complete wins over empty slots (the server value is the '
        'truth)', () async {
      when(() => getStatus(any())).thenAnswer(
        (_) async => const Right(DocumentsStatus(complete: true)),
      );
      final cubit = await opened();
      expect(cubit.state.documentsMissing, isNull);
    });

    test('incomplete with both slots filled: nothing to name, nothing '
        'blocked', () async {
      when(() => getStatus(any())).thenAnswer(
        (_) async => const Right(
          DocumentsStatus(
            complete: false,
            passport: _passport,
            attachments: [_attachment],
          ),
        ),
      );
      final cubit = await opened();
      expect(cubit.state.documentsMissing, isNull);
      expect(cubit.state.needsDocuments, isFalse);
    });

    // A failed check proves nothing (FR-023a): Review is as before.
    for (final failure in const [
      Failure.network(),
      Failure.timeout(),
      Failure.server(statusCode: 500),
      // Prod has no documents service.
      Failure.server(statusCode: 404),
      Failure.unauthorized(),
      Failure.unknown(),
    ]) {
      test('$failure: no notice, Send allowed', () async {
        when(() => getStatus(any())).thenAnswer((_) async => Left(failure));
        final cubit = await opened();
        expect(cubit.state.documentsMissing, isNull);
        expect(cubit.state.needsDocuments, isFalse);
        await cubit.send();
        verify(() => submit(any())).called(1);
        expect(cubit.state.status, ReviewStatus.sent);
      });
    }

    test('init does not wait for a slow documents check', () async {
      final reply = Completer<Either<Failure, DocumentsStatus>>();
      when(() => getStatus(any())).thenAnswer((_) => reply.future);
      final cubit = build();
      // The other checks finish; only the documents one is open. The page
      // never awaits init, and Send is allowed meanwhile.
      unawaited(cubit.init());
      await pumpEventQueue();
      expect(cubit.state.needsDocuments, isFalse);
      reply.complete(const Right(_none));
      await pumpEventQueue();
      expect(cubit.state.documentsMissing, _both);
    });
  });

  group('the server refuses the send (FR-023b)', () {
    test('DocumentsMissing: the notice, no failure banner, everything '
        'kept', () async {
      when(() => submit(any())).thenAnswer(
        (_) async => Right(DocumentsMissing(const {DocumentType.passport})),
      );
      final cubit = await opened();
      await cubit.send();
      expect(cubit.state.documentsMissing, {DocumentType.passport});
      expect(cubit.state.status, ReviewStatus.ready);
      expect(cubit.state.status, isNot(ReviewStatus.failed));
      expect(cubit.state.isLocked, isFalse);
      expect(repository.current?.count, 3);
      expect(repository.draft, _draft);
      // Send is now unavailable until the documents are checked again.
      await cubit.send();
      verify(() => submit(any())).called(1);
    });
  });

  group('recheckDocuments (FR-023c)', () {
    test('asks the server again, never the cached status, and the '
        'notice goes once the documents are uploaded', () async {
      when(() => getStatus(any())).thenAnswer((_) async => const Right(_none));
      final cubit = await opened();
      expect(cubit.state.needsDocuments, isTrue);
      when(() => getStatus(any())).thenAnswer(
        (_) async => const Right(DocumentsStatus(complete: true)),
      );
      await cubit.recheckDocuments();
      verify(() => getStatus(params(refresh: true))).called(1);
      expect(cubit.state.documentsMissing, isNull);
      await cubit.send();
      verify(() => submit(any())).called(1);
    });

    test('one uploaded, one not: the notice narrows to the other', () async {
      when(() => getStatus(any())).thenAnswer((_) async => const Right(_none));
      final cubit = await opened();
      when(() => getStatus(any())).thenAnswer(
        (_) async => const Right(
          DocumentsStatus(complete: false, passport: _passport),
        ),
      );
      await cubit.recheckDocuments();
      expect(cubit.state.documentsMissing, {DocumentType.attachment});
    });

    test('a failed recheck clears the notice: it never blocks', () async {
      when(() => getStatus(any())).thenAnswer((_) async => const Right(_none));
      final cubit = await opened();
      when(
        () => getStatus(any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      await cubit.recheckDocuments();
      expect(cubit.state.documentsMissing, isNull);
      expect(cubit.state.needsDocuments, isFalse);
    });

    test('a recheck that finds them missing again after a refusal keeps '
        'the notice', () async {
      when(() => submit(any())).thenAnswer(
        (_) async => Right(DocumentsMissing(_both)),
      );
      when(() => getStatus(any())).thenAnswer((_) async => const Right(_none));
      final cubit = await opened();
      await cubit.recheckDocuments();
      expect(cubit.state.documentsMissing, _both);
    });

    // Picked: a send in progress is never touched. A recheck asked for
    // while sending makes no request, and one whose answer arrives after
    // the send started is dropped, so the state the send is in (and the
    // refusal it may bring) is the only truth.
    test('while sending: no request is made', () async {
      final reply = Completer<Either<Failure, ApplyOutcome>>();
      when(() => submit(any())).thenAnswer((_) => reply.future);
      final cubit = await opened();
      clearInteractions(getStatus);
      final sending = cubit.send();
      await pumpEventQueue();
      expect(cubit.state.status, ReviewStatus.sending);
      await cubit.recheckDocuments();
      verifyNever(() => getStatus(any()));
      expect(cubit.state.status, ReviewStatus.sending);
      reply.complete(const Right(NotSentOffline()));
      await sending;
    });

    test('an answer that arrives after the send started is dropped, '
        'the send status untouched', () async {
      final late = Completer<Either<Failure, DocumentsStatus>>();
      final reply = Completer<Either<Failure, ApplyOutcome>>();
      final cubit = await opened();
      when(() => getStatus(any())).thenAnswer((_) => late.future);
      when(() => submit(any())).thenAnswer((_) => reply.future);
      final recheck = cubit.recheckDocuments();
      final sending = cubit.send();
      await pumpEventQueue();
      late.complete(const Right(_none));
      await recheck;
      expect(cubit.state.documentsMissing, isNull);
      expect(cubit.state.status, ReviewStatus.sending);
      reply.complete(const Right(NotSentOffline()));
      await sending;
      expect(cubit.state.status, ReviewStatus.offline);
    });
  });
}
