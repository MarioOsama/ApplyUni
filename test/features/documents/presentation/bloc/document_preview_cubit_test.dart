import 'dart:async';
import 'dart:typed_data';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_document_content_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetContent extends Mock implements GetDocumentContentUseCase {}

class _MockDelete extends Mock implements DeleteDocumentUseCase {}

class _MockGetConnectivity extends Mock
    implements GetConnectivityStatusUseCase {}

class _MockScreenPrivacy extends Mock implements ScreenPrivacy {}

final _bytes = Uint8List.fromList([1, 2, 3, 4]);

DocumentContent _content(FileKind kind) =>
    DocumentContent(kind: kind, bytes: _bytes);

void main() {
  late _MockGetContent getContent;
  late _MockDelete delete;
  late _MockGetConnectivity getConnectivity;
  late _MockScreenPrivacy privacy;
  late StreamController<bool> captured;

  setUpAll(() {
    registerFallbackValue(DocumentType.passport);
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getContent = _MockGetContent();
    delete = _MockDelete();
    when(() => delete(any())).thenAnswer((_) async => const Right(unit));
    getConnectivity = _MockGetConnectivity();
    privacy = _MockScreenPrivacy();
    captured = StreamController<bool>.broadcast();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(() => privacy.enable()).thenAnswer((_) async {});
    when(() => privacy.disable()).thenAnswer((_) async {});
    when(() => privacy.captured).thenAnswer((_) => captured.stream);
  });

  tearDown(() => captured.close());

  DocumentPreviewCubit build() => DocumentPreviewCubit(
    getContent: getContent,
    deleteDocument: delete,
    getConnectivity: getConnectivity,
    screenPrivacy: privacy,
  );

  void content(FileKind kind) => when(
    () => getContent(any()),
  ).thenAnswer((_) async => Right(_content(kind)));

  void fails(Failure failure) =>
      when(() => getContent(any())).thenAnswer((_) async => Left(failure));

  test('starts opening, and asks for nothing until opened', () async {
    final cubit = build();
    addTearDown(cubit.close);

    expect(cubit.state, const DocumentPreviewState.opening());
    verifyNever(() => getContent(any()));
    verifyNever(() => privacy.enable());
  });

  group('open', () {
    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'a JPEG → opening, image',
      setUp: () => content(FileKind.jpg),
      build: build,
      act: (cubit) => cubit.open(DocumentType.passport),
      expect: () => [
        const DocumentPreviewState.opening(),
        DocumentPreviewState.image(bytes: _bytes),
      ],
      verify: (_) => verify(() => getContent(DocumentType.passport)).called(1),
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'a PNG → image',
      setUp: () => content(FileKind.png),
      build: build,
      act: (cubit) => cubit.open(DocumentType.attachment),
      expect: () => [
        const DocumentPreviewState.opening(),
        DocumentPreviewState.image(bytes: _bytes),
      ],
      verify: (_) =>
          verify(() => getContent(DocumentType.attachment)).called(1),
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'a PDF → pdf on page 1 of an unknown count',
      setUp: () => content(FileKind.pdf),
      build: build,
      act: (cubit) => cubit.open(DocumentType.attachment),
      expect: () => [
        const DocumentPreviewState.opening(),
        DocumentPreviewState.pdf(bytes: _bytes),
      ],
      verify: (cubit) {
        final state = cubit.state as DocumentPreviewPdf;
        expect(state.page, 1);
        expect(state.pages, 0);
      },
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'an unknown kind → cannotShow',
      setUp: () => content(FileKind.unknown),
      build: build,
      act: (cubit) => cubit.open(DocumentType.attachment),
      expect: () => [
        const DocumentPreviewState.opening(),
        const DocumentPreviewState.cannotShow(),
      ],
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'a lost connection during the fetch → offline',
      setUp: () => fails(const Failure.network()),
      build: build,
      act: (cubit) => cubit.open(DocumentType.passport),
      expect: () => [
        const DocumentPreviewState.opening(),
        const DocumentPreviewState.offline(),
      ],
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'offline before the fetch → offline, and nothing is fetched',
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline)),
      build: build,
      act: (cubit) => cubit.open(DocumentType.passport),
      expect: () => [
        const DocumentPreviewState.opening(),
        const DocumentPreviewState.offline(),
      ],
      verify: (_) => verifyNever(() => getContent(any())),
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'a connectivity check that fails counts as online',
      setUp: () {
        when(
          () => getConnectivity(any()),
        ).thenAnswer((_) async => const Left(Failure.unknown()));
        content(FileKind.png);
      },
      build: build,
      act: (cubit) => cubit.open(DocumentType.passport),
      expect: () => [
        const DocumentPreviewState.opening(),
        DocumentPreviewState.image(bytes: _bytes),
      ],
    );

    for (final failure in <Failure>[
      const Failure.server(statusCode: 404),
      const Failure.server(statusCode: 500),
      const Failure.timeout(),
      const Failure.unknown(),
    ]) {
      blocTest<DocumentPreviewCubit, DocumentPreviewState>(
        '$failure → failure with Try again',
        setUp: () => fails(failure),
        build: build,
        act: (cubit) => cubit.open(DocumentType.passport),
        expect: () => [
          const DocumentPreviewState.opening(),
          const DocumentPreviewState.failure(retryable: true),
        ],
      );
    }

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      '401 → nothing more: the session handler takes over',
      setUp: () => fails(const Failure.unauthorized()),
      build: build,
      act: (cubit) => cubit.open(DocumentType.passport),
      expect: () => [const DocumentPreviewState.opening()],
    );
  });

  group('retry', () {
    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'from a failure: opening again, then the file; the same slot',
      setUp: () {
        var calls = 0;
        when(() => getContent(any())).thenAnswer(
          (_) async => ++calls == 1
              ? const Left(Failure.server(statusCode: 500))
              : Right(_content(FileKind.jpg)),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.open(DocumentType.attachment);
        await cubit.retry();
      },
      expect: () => [
        const DocumentPreviewState.opening(),
        const DocumentPreviewState.failure(retryable: true),
        const DocumentPreviewState.opening(),
        DocumentPreviewState.image(bytes: _bytes),
      ],
      verify: (_) {
        verify(() => getContent(DocumentType.attachment)).called(2);
        // One enable for the whole preview, not one per try.
        verify(() => privacy.enable()).called(1);
      },
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'from offline once the phone is back online',
      setUp: () {
        var asked = 0;
        when(() => getConnectivity(any())).thenAnswer(
          (_) async => Right(
            ++asked == 1
                ? ConnectivityStatus.offline
                : ConnectivityStatus.online,
          ),
        );
        content(FileKind.pdf);
      },
      build: build,
      act: (cubit) async {
        await cubit.open(DocumentType.passport);
        await cubit.retry();
      },
      expect: () => [
        const DocumentPreviewState.opening(),
        const DocumentPreviewState.offline(),
        const DocumentPreviewState.opening(),
        DocumentPreviewState.pdf(bytes: _bytes),
      ],
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'before open: nothing happens',
      build: build,
      act: (cubit) => cubit.retry(),
      expect: () => <DocumentPreviewState>[],
      verify: (_) => verifyNever(() => getContent(any())),
    );

    test('an older answer never replaces a newer one', () async {
      final first = Completer<Either<Failure, DocumentContent>>();
      var calls = 0;
      when(() => getContent(any())).thenAnswer((_) {
        calls++;
        return calls == 1
            ? first.future
            : Future.value(Right(_content(FileKind.png)));
      });
      final cubit = build();
      addTearDown(cubit.close);

      final slow = cubit.open(DocumentType.passport);
      await pumpEventQueue();
      await cubit.retry();
      first.complete(Right(_content(FileKind.pdf)));
      await slow;

      expect(cubit.state, DocumentPreviewState.image(bytes: _bytes));
    });
  });

  group('pageChanged', () {
    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'in the pdf state: sets the page and the count, keeping the bytes',
      setUp: () => content(FileKind.pdf),
      build: build,
      act: (cubit) async {
        await cubit.open(DocumentType.attachment);
        cubit
          ..pageChanged(1, 2)
          ..pageChanged(2, 2);
      },
      skip: 2,
      expect: () => [
        DocumentPreviewState.pdf(bytes: _bytes, pages: 2),
        DocumentPreviewState.pdf(bytes: _bytes, page: 2, pages: 2),
      ],
      verify: (cubit) {
        // The same instance, not a copy of the document.
        expect(
          identical((cubit.state as DocumentPreviewPdf).bytes, _bytes),
          isTrue,
        );
      },
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'the same page again emits nothing',
      setUp: () => content(FileKind.pdf),
      build: build,
      act: (cubit) async {
        await cubit.open(DocumentType.attachment);
        cubit
          ..pageChanged(1, 3)
          ..pageChanged(1, 3);
      },
      skip: 2,
      expect: () => [
        DocumentPreviewState.pdf(bytes: _bytes, pages: 3),
      ],
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'a page outside the document is ignored',
      setUp: () => content(FileKind.pdf),
      build: build,
      act: (cubit) async {
        await cubit.open(DocumentType.attachment);
        cubit
          ..pageChanged(0, 2)
          ..pageChanged(3, 2)
          ..pageChanged(1, 0);
      },
      skip: 2,
      expect: () => <DocumentPreviewState>[],
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'outside the pdf state: ignored',
      setUp: () => content(FileKind.jpg),
      build: build,
      act: (cubit) async {
        cubit.pageChanged(1, 2); // opening
        await cubit.open(DocumentType.passport);
        cubit.pageChanged(1, 2); // image
      },
      expect: () => [
        const DocumentPreviewState.opening(),
        DocumentPreviewState.image(bytes: _bytes),
      ],
    );
  });

  group('contentUnreadable', () {
    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'a damaged image or PDF → failure with Try again',
      setUp: () => content(FileKind.pdf),
      build: build,
      act: (cubit) async {
        await cubit.open(DocumentType.attachment);
        cubit.contentUnreadable();
      },
      skip: 2,
      expect: () => [const DocumentPreviewState.failure(retryable: true)],
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'does nothing while no file shows',
      build: build,
      act: (cubit) => cubit.contentUnreadable(),
      expect: () => <DocumentPreviewState>[],
    );
  });

  group('captured', () {
    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'true then false flips the flag on the file that shows',
      setUp: () => content(FileKind.jpg),
      build: build,
      act: (cubit) async {
        await cubit.open(DocumentType.passport);
        captured.add(true);
        await pumpEventQueue();
        captured.add(false);
        await pumpEventQueue();
      },
      skip: 2,
      expect: () => [
        DocumentPreviewState.image(bytes: _bytes, captured: true),
        DocumentPreviewState.image(bytes: _bytes),
      ],
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'the flag survives a move to the next state',
      setUp: () => content(FileKind.png),
      build: build,
      act: (cubit) async {
        captured.add(true);
        await pumpEventQueue();
        await cubit.open(DocumentType.passport);
      },
      // The opening that open() emits equals the current state, so bloc
      // drops it.
      expect: () => [
        const DocumentPreviewState.opening(captured: true),
        DocumentPreviewState.image(bytes: _bytes, captured: true),
      ],
    );

    blocTest<DocumentPreviewCubit, DocumentPreviewState>(
      'an error state carries it too',
      setUp: () => fails(const Failure.network()),
      build: build,
      act: (cubit) async {
        captured.add(true);
        await pumpEventQueue();
        await cubit.open(DocumentType.passport);
      },
      skip: 1,
      expect: () => [const DocumentPreviewState.offline(captured: true)],
    );

    test('is listened to before privacy is turned on', () async {
      final order = <String>[];
      when(() => privacy.captured).thenAnswer((_) {
        order.add('captured');
        return captured.stream;
      });
      when(() => privacy.enable()).thenAnswer((_) async {
        order.add('enable');
      });
      content(FileKind.jpg);
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(DocumentType.passport);

      expect(order, ['captured', 'enable']);
    });
  });

  group('screen privacy', () {
    test('open turns it on once, even after retries', () async {
      content(FileKind.jpg);
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(DocumentType.passport);
      await cubit.retry();

      verify(() => privacy.enable()).called(1);
      verifyNever(() => privacy.disable());
    });

    test('is on before the bytes are fetched', () async {
      final order = <String>[];
      when(() => privacy.enable()).thenAnswer((_) async {
        order.add('enable');
      });
      when(() => getContent(any())).thenAnswer((_) async {
        order.add('fetch');
        return Right(_content(FileKind.jpg));
      });
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.open(DocumentType.passport);

      expect(order, ['enable', 'fetch']);
    });

    test('close turns it off exactly once', () async {
      content(FileKind.jpg);
      final cubit = build();
      await cubit.open(DocumentType.passport);

      await cubit.close();
      await cubit.close();

      verify(() => privacy.disable()).called(1);
    });

    test('closed before open: privacy was never on, so no disable', () async {
      final cubit = build();

      await cubit.close();

      verifyNever(() => privacy.enable());
      verifyNever(() => privacy.disable());
    });

    test('closed while the fetch is under way: disabled, and the late '
        'answer is dropped', () async {
      final reply = Completer<Either<Failure, DocumentContent>>();
      when(() => getContent(any())).thenAnswer((_) => reply.future);
      final cubit = build();
      final states = <DocumentPreviewState>[];
      final subscription = cubit.stream.listen(states.add);
      addTearDown(subscription.cancel);

      final opening = cubit.open(DocumentType.passport);
      await pumpEventQueue();
      await cubit.close();
      reply.complete(Right(_content(FileKind.jpg)));
      await opening;
      await pumpEventQueue();

      verify(() => privacy.disable()).called(1);
      expect(states, [const DocumentPreviewState.opening()]);
    });

    test('closed while privacy is still being turned on: still turned '
        'off', () async {
      final enabling = Completer<void>();
      when(() => privacy.enable()).thenAnswer((_) => enabling.future);
      final cubit = build();

      final opening = cubit.open(DocumentType.passport);
      await pumpEventQueue();
      await cubit.close();
      enabling.complete();
      await opening;

      verify(() => privacy.disable()).called(1);
      verifyNever(() => getContent(any()));
    });

    test('close stops listening to captured', () async {
      content(FileKind.jpg);
      final cubit = build();
      await cubit.open(DocumentType.passport);
      await cubit.close();

      expect(captured.hasListener, isFalse);
      // A late event is harmless.
      captured.add(true);
    });

    test('nothing is emitted after close', () async {
      content(FileKind.jpg);
      final cubit = build();
      await cubit.open(DocumentType.passport);
      final states = <DocumentPreviewState>[];
      final subscription = cubit.stream.listen(states.add);
      addTearDown(subscription.cancel);

      await cubit.close();
      await pumpEventQueue();

      expect(states, isEmpty);
    });
  });

  group('delete', () {
    Future<DocumentPreviewCubit> opened({
      FileKind kind = FileKind.png,
      DocumentType type = DocumentType.passport,
    }) async {
      content(kind);
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open(type);
      return cubit;
    }

    test('success: deleted, deleting flagged for the whole request and '
        'left on, and the bytes stay out of the log', () async {
      final cubit = await opened(type: DocumentType.attachment);
      final reply = Completer<Either<Failure, Unit>>();
      when(() => delete(any())).thenAnswer((_) => reply.future);
      final states = <DocumentPreviewState>[];
      cubit.stream.listen(states.add);

      final outcome = cubit.delete();
      await pumpEventQueue();
      expect(
        cubit.state,
        DocumentPreviewState.image(bytes: _bytes, deleting: true),
      );
      reply.complete(const Right(unit));

      expect(await outcome, DeleteOutcome.deleted);
      await pumpEventQueue();
      expect(states, [
        DocumentPreviewState.image(bytes: _bytes, deleting: true),
      ]);
      verify(() => delete(DocumentType.attachment)).called(1);
    });

    test('after deleted the cubit emits nothing more: not a late file, a '
        'page, a recording or a failure', () async {
      content(FileKind.pdf);
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.open(DocumentType.attachment);
      expect(await cubit.delete(), DeleteOutcome.deleted);
      final states = <DocumentPreviewState>[];
      cubit.stream.listen(states.add);

      cubit.pageChanged(1, 3);
      captured.add(true);
      cubit.contentUnreadable();
      await cubit.retry();
      await cubit.close();
      await pumpEventQueue();

      expect(states, isEmpty);
      // Retry came after the delete: it fetched nothing either.
      verify(() => getContent(any())).called(1);
    });

    test('a fetch that lands during the request carries deleting', () async {
      final fetch = Completer<Either<Failure, DocumentContent>>();
      when(() => getContent(any())).thenAnswer((_) => fetch.future);
      final cubit = build();
      addTearDown(cubit.close);
      unawaited(cubit.open(DocumentType.passport));
      await pumpEventQueue();
      final reply = Completer<Either<Failure, Unit>>();
      when(() => delete(any())).thenAnswer((_) => reply.future);
      final outcome = cubit.delete();
      await pumpEventQueue();

      fetch.complete(Right(_content(FileKind.jpg)));
      await pumpEventQueue();
      expect(
        cubit.state,
        DocumentPreviewState.image(bytes: _bytes, deleting: true),
      );

      captured.add(true);
      await pumpEventQueue();
      expect(
        cubit.state,
        DocumentPreviewState.image(
          bytes: _bytes,
          captured: true,
          deleting: true,
        ),
      );
      reply.complete(const Left(Failure.network()));
      await outcome;
    });

    test('a failure: failed, deleting cleared, the preview stays', () async {
      final cubit = await opened();
      when(
        () => delete(any()),
      ).thenAnswer((_) async => const Left(Failure.server(statusCode: 500)));
      final states = <DocumentPreviewState>[];
      cubit.stream.listen(states.add);

      expect(await cubit.delete(), DeleteOutcome.failed);
      await pumpEventQueue();

      expect(states, [
        DocumentPreviewState.image(bytes: _bytes, deleting: true),
        DocumentPreviewState.image(bytes: _bytes),
      ]);
      // Delete can be tried again.
      when(() => delete(any())).thenAnswer((_) async => const Right(unit));
      expect(await cubit.delete(), DeleteOutcome.deleted);
    });

    test('a 401: signedOut, deleting cleared', () async {
      final cubit = await opened();
      when(
        () => delete(any()),
      ).thenAnswer((_) async => const Left(Failure.unauthorized()));

      expect(await cubit.delete(), DeleteOutcome.signedOut);

      expect(cubit.state, DocumentPreviewState.image(bytes: _bytes));
    });

    test('offline: offline, no call, nothing emitted', () async {
      final cubit = await opened();
      when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));
      final states = <DocumentPreviewState>[];
      cubit.stream.listen(states.add);

      expect(await cubit.isOffline(), isTrue);
      expect(await cubit.delete(), DeleteOutcome.offline);
      await pumpEventQueue();

      verifyNever(() => delete(any()));
      expect(states, isEmpty);
    });

    test('before open: ignored, no call', () async {
      final cubit = build();
      addTearDown(cubit.close);

      expect(await cubit.delete(), DeleteOutcome.ignored);

      verifyNever(() => delete(any()));
    });

    test('a second delete while one runs is ignored', () async {
      final cubit = await opened();
      final reply = Completer<Either<Failure, Unit>>();
      when(() => delete(any())).thenAnswer((_) => reply.future);
      final first = cubit.delete();
      await pumpEventQueue();

      expect(await cubit.delete(), DeleteOutcome.ignored);
      reply.complete(const Right(unit));
      expect(await first, DeleteOutcome.deleted);

      verify(() => delete(any())).called(1);
    });

    test('two taps in the same instant send one request', () async {
      final cubit = await opened();

      final outcomes = await Future.wait([cubit.delete(), cubit.delete()]);

      expect(outcomes, [DeleteOutcome.deleted, DeleteOutcome.ignored]);
      verify(() => delete(any())).called(1);
    });

    test('closed mid-request: answers, and emits nothing', () async {
      final cubit = await opened();
      final reply = Completer<Either<Failure, Unit>>();
      when(() => delete(any())).thenAnswer((_) => reply.future);
      final outcome = cubit.delete();
      await pumpEventQueue();

      await cubit.close();
      reply.complete(const Left(Failure.server(statusCode: 500)));

      expect(await outcome, DeleteOutcome.failed);
    });

    test('deleting is kept by the other states too: page, offline, '
        'failure', () async {
      final cubit = await opened(kind: FileKind.pdf);
      final reply = Completer<Either<Failure, Unit>>();
      when(() => delete(any())).thenAnswer((_) => reply.future);
      final outcome = cubit.delete();
      await pumpEventQueue();

      cubit.pageChanged(2, 3);
      expect((cubit.state as DocumentPreviewPdf).deleting, isTrue);
      cubit.contentUnreadable();
      expect(
        cubit.state,
        const DocumentPreviewState.failure(retryable: true, deleting: true),
      );
      when(
        () => getContent(any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      await cubit.retry();
      expect(cubit.state, const DocumentPreviewState.offline(deleting: true));

      reply.complete(const Left(Failure.network()));
      await outcome;
    });
  });

  group('toString', () {
    test('no state prints the bytes', () {
      final bytes = Uint8List.fromList([7, 7, 7, 7, 7]);
      final states = <DocumentPreviewState>[
        const DocumentPreviewState.opening(),
        DocumentPreviewState.image(bytes: bytes),
        DocumentPreviewState.pdf(bytes: bytes, page: 2, pages: 3),
        const DocumentPreviewState.cannotShow(),
        const DocumentPreviewState.failure(retryable: true),
        const DocumentPreviewState.offline(captured: true),
      ];

      for (final state in states) {
        expect('$state', isNot(contains('7, 7')));
        expect('$state', isNot(contains('[7')));
        expect('$state', startsWith('DocumentPreviewState.'));
      }
      expect(
        '${states[2]}',
        'DocumentPreviewState.pdf(page: 2, pages: 3, captured: false, '
            'deleting: false)',
      );
    });

    test('deleting is printed, the bytes still are not', () {
      final state = DocumentPreviewState.image(bytes: _bytes, deleting: true);
      expect(
        '$state',
        'DocumentPreviewState.image(captured: false, deleting: true)',
      );
    });
  });
}
