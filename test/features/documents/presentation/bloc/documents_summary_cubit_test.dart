import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetStatus extends Mock implements GetDocumentsStatusUseCase {}

class _MockWatchStatus extends Mock implements WatchDocumentsStatusUseCase {}

const _none = DocumentsStatus(complete: false);
const _both = DocumentsStatus(
  complete: true,
  passport: StoredDocument(
    type: DocumentType.passport,
    fileName: 'secret-passport.jpg',
    kind: FileKind.jpg,
  ),
  attachment: StoredDocument(
    type: DocumentType.attachment,
    fileName: 'secret-attachment.pdf',
    kind: FileKind.pdf,
  ),
);

void main() {
  late _MockGetStatus getStatus;
  late _MockWatchStatus watchStatus;
  late StreamController<DocumentsStatus> changes;

  setUpAll(() {
    registerFallbackValue(const GetDocumentsStatusParams());
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getStatus = _MockGetStatus();
    watchStatus = _MockWatchStatus();
    changes = StreamController<DocumentsStatus>.broadcast();
    addTearDown(changes.close);
    when(() => watchStatus(any())).thenAnswer((_) => changes.stream);
  });

  DocumentsSummaryCubit build() =>
      DocumentsSummaryCubit(getStatus: getStatus, watchStatus: watchStatus);

  void answer(Either<Failure, DocumentsStatus> result) =>
      when(() => getStatus(any())).thenAnswer((_) async => result);

  test('starts unknown and asks for nothing', () {
    final cubit = build();
    addTearDown(cubit.close);

    expect(cubit.state, const DocumentsSummaryState.unknown());
    verifyNever(() => getStatus(any()));
  });

  blocTest<DocumentsSummaryCubit, DocumentsSummaryState>(
    'load reads the status without asking the server again',
    setUp: () => answer(const Right(_both)),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [const DocumentsSummaryState.known(_both)],
    verify: (_) {
      final params =
          verify(() => getStatus(captureAny())).captured.single
              as GetDocumentsStatusParams;
      expect(params.refresh, isFalse);
    },
  );

  blocTest<DocumentsSummaryCubit, DocumentsSummaryState>(
    'a failed load stays unknown, whatever the failure',
    setUp: () => answer(const Left(Failure.network())),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => <DocumentsSummaryState>[],
    verify: (cubit) =>
        expect(cubit.state, const DocumentsSummaryState.unknown()),
  );

  blocTest<DocumentsSummaryCubit, DocumentsSummaryState>(
    'a load that fails after one that worked drops the summary',
    setUp: () {
      var calls = 0;
      when(() => getStatus(any())).thenAnswer(
        (_) async =>
            calls++ == 0 ? const Right(_both) : const Left(Failure.network()),
      );
    },
    build: build,
    act: (cubit) async {
      await cubit.load();
      await cubit.load();
    },
    expect: () => [
      const DocumentsSummaryState.known(_both),
      const DocumentsSummaryState.unknown(),
    ],
  );

  blocTest<DocumentsSummaryCubit, DocumentsSummaryState>(
    'a status from the stream replaces the summary, even before a load',
    build: build,
    act: (cubit) async {
      changes
        ..add(_none)
        ..add(_both);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => [
      const DocumentsSummaryState.known(_none),
      const DocumentsSummaryState.known(_both),
    ],
    verify: (_) => verifyNever(() => getStatus(any())),
  );

  blocTest<DocumentsSummaryCubit, DocumentsSummaryState>(
    'a status from the stream after a failed load shows it',
    setUp: () => answer(const Left(Failure.unknown())),
    build: build,
    act: (cubit) async {
      await cubit.load();
      changes.add(_both);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => [const DocumentsSummaryState.known(_both)],
  );

  test(
    'a slow load does not overwrite a newer status from the stream',
    () async {
      final slow = Completer<Either<Failure, DocumentsStatus>>();
      when(() => getStatus(any())).thenAnswer((_) => slow.future);
      final cubit = build();
      addTearDown(cubit.close);

      final loading = cubit.load();
      changes.add(_both);
      await Future<void>.delayed(Duration.zero);
      slow.complete(const Right(_none));
      await loading;

      expect(cubit.state, const DocumentsSummaryState.known(_both));
    },
  );

  test('an answer after close is dropped, and the stream is let go', () async {
    final slow = Completer<Either<Failure, DocumentsStatus>>();
    when(() => getStatus(any())).thenAnswer((_) => slow.future);
    final cubit = build();
    final states = <DocumentsSummaryState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);

    final loading = cubit.load();
    await cubit.close();
    slow.complete(const Right(_both));
    await loading;
    changes.add(_both);
    await Future<void>.delayed(Duration.zero);

    expect(states, isEmpty);
    expect(changes.hasListener, isFalse);
  });

  test('toString never prints a file name', () {
    expect(
      const DocumentsSummaryState.known(_both).toString(),
      isNot(contains('secret')),
    );
  });
}
