import 'dart:async';

import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/discard_picked_file_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/pick_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/start_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_state.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockPick extends Mock implements PickDocumentUseCase {}

class _MockDiscard extends Mock implements DiscardPickedFileUseCase {}

class _MockStart extends Mock implements StartUploadUseCase {}

const _secretFile = PickedFile(
  name: 'secret-passport.jpg',
  lengthInBytes: 10,
  kind: FileKind.jpg,
  path: '/tmp/secret-passport.jpg',
);

const _pickPassport = PickDocumentParams(
  PickSource.files,
  DocumentType.passport,
);

void main() {
  late _MockPick pick;
  late _MockStart start;
  late _MockDiscard discard;

  setUpAll(() {
    registerFallbackValue(_pickPassport);
    registerFallbackValue(_secretFile);
    registerFallbackValue(
      const StartUploadParams(DocumentType.passport, _secretFile),
    );
  });

  setUp(() {
    pick = _MockPick();
    start = _MockStart();
    discard = _MockDiscard();
    when(() => discard(any())).thenAnswer((_) async => const Right(unit));
  });

  UploadFlowCubit build() => UploadFlowCubit(
    pickDocument: pick,
    startUpload: start,
    discardPickedFile: discard,
  );

  void picks(PickResult result) => when(
    () => pick(any()),
  ).thenAnswer((_) async => Right(result));

  void starts(UploadStartResult result) => when(
    () => start(any()),
  ).thenAnswer((_) async => Right(result));

  test('starts idle', () => expect(build().state, const UploadFlowIdle()));

  group('opening the type sheet', () {
    blocTest<UploadFlowCubit, UploadFlowState>(
      'begin opens D.2 with the running types disabled',
      build: build,
      act: (cubit) => cubit.begin({DocumentType.passport}),
      expect: () => [
        const UploadFlowState.typePicker(disabled: {DocumentType.passport}),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a double begin opens one sheet',
      build: build,
      act: (cubit) => cubit
        ..begin({})
        ..begin({DocumentType.attachment}),
      expect: () => [const UploadFlowState.typePicker(disabled: {})],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'dismissing D.2 returns to idle, and begin works again',
      build: build,
      act: (cubit) => cubit
        ..begin({})
        ..typeChosen(null)
        ..begin({}),
      expect: () => [
        const UploadFlowState.typePicker(disabled: {}),
        const UploadFlowState.idle(),
        const UploadFlowState.typePicker(disabled: {}),
      ],
    );
  });

  group('the limit of attachments in D.2', () {
    blocTest<UploadFlowCubit, UploadFlowState>(
      'begin carries the maximum for the note, and what is disabled',
      build: build,
      act: (cubit) => cubit.begin({DocumentType.attachment}, maxAttachments: 7),
      expect: () => [
        const UploadFlowState.typePicker(
          disabled: {DocumentType.attachment},
          maxAttachments: 7,
        ),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'the maximum defaults to ten',
      build: build,
      act: (cubit) => cubit.begin({}),
      verify: (cubit) =>
          expect((cubit.state as UploadFlowTypePicker).maxAttachments, 10),
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'the store refusing an attachment (limitReached) comes back to D.2 '
      'with Attachment disabled and the same note; nothing was sent',
      setUp: () {
        picks(const Picked(_secretFile));
        starts(UploadStartResult.limitReached);
      },
      build: build,
      act: (cubit) async {
        cubit
          ..begin({DocumentType.passport}, maxAttachments: 7)
          ..typeChosen(DocumentType.attachment);
        await cubit.sourceChosen(PickSource.files);
      },
      skip: 3,
      expect: () => [
        const UploadFlowState.typePicker(
          disabled: {DocumentType.passport, DocumentType.attachment},
          maxAttachments: 7,
        ),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a dismissed D.2 after the refusal returns to idle',
      setUp: () {
        picks(const Picked(_secretFile));
        starts(UploadStartResult.limitReached);
      },
      build: build,
      act: (cubit) async {
        cubit
          ..begin({})
          ..typeChosen(DocumentType.attachment);
        await cubit.sourceChosen(PickSource.files);
        cubit.typeChosen(null);
      },
      skip: 4,
      expect: () => [const UploadFlowState.idle()],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a passport that is busy is not the limit: back to idle',
      setUp: () {
        picks(const Picked(_secretFile));
        starts(UploadStartResult.busy);
      },
      build: build,
      act: (cubit) async {
        cubit
          ..begin({})
          ..typeChosen(DocumentType.passport);
        await cubit.sourceChosen(PickSource.files);
      },
      skip: 3,
      expect: () => [const UploadFlowState.idle()],
    );
  });

  group('choosing a type', () {
    blocTest<UploadFlowCubit, UploadFlowState>(
      'an empty slot goes straight to D.3',
      build: build,
      act: (cubit) => cubit
        ..begin({})
        ..typeChosen(DocumentType.passport),
      skip: 1,
      expect: () => [
        const UploadFlowState.sourcePicker(type: DocumentType.passport),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a filled passport asks D.9 first',
      build: build,
      act: (cubit) => cubit
        ..begin({})
        ..typeChosen(DocumentType.passport, currentName: 'old.jpg'),
      skip: 1,
      expect: () => [
        const UploadFlowState.confirmReplace(
          type: DocumentType.passport,
          currentName: 'old.jpg',
        ),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'an attachment goes straight to D.3, even when a name is passed: it '
      'adds a file and replaces none',
      build: build,
      act: (cubit) => cubit
        ..begin({})
        ..typeChosen(DocumentType.attachment, currentName: 'old.pdf'),
      skip: 1,
      expect: () => [
        const UploadFlowState.sourcePicker(type: DocumentType.attachment),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a type D.2 showed disabled cannot be chosen: the flow ends',
      build: build,
      act: (cubit) => cubit
        ..begin({DocumentType.attachment})
        ..typeChosen(DocumentType.attachment),
      skip: 1,
      expect: () => [const UploadFlowState.idle()],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a stale type answer, with no D.2 open, is ignored',
      build: build,
      act: (cubit) => cubit.typeChosen(DocumentType.passport),
      expect: () => <UploadFlowState>[],
    );
  });

  group('the replace question', () {
    UploadFlowCubit atReplace() => build()
      ..begin({})
      ..typeChosen(DocumentType.passport, currentName: 'old.jpg');

    blocTest<UploadFlowCubit, UploadFlowState>(
      'Replace goes to D.3, remembering the current name',
      build: atReplace,
      act: (cubit) => cubit.replaceAnswered(true),
      expect: () => [
        const UploadFlowState.sourcePicker(
          type: DocumentType.passport,
          currentName: 'old.jpg',
        ),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      '"Keep the current one" ends the flow: nothing is picked or sent',
      build: atReplace,
      act: (cubit) => cubit.replaceAnswered(false),
      expect: () => [const UploadFlowState.idle()],
      verify: (_) {
        verifyNever(() => pick(any()));
        verifyNever(() => start(any()));
      },
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'dismissing D.9 ends the flow, and begin works again',
      build: atReplace,
      act: (cubit) => cubit
        ..replaceAnswered(null)
        ..begin({}),
      expect: () => [
        const UploadFlowState.idle(),
        const UploadFlowState.typePicker(disabled: {}),
      ],
      verify: (_) {
        verifyNever(() => pick(any()));
        verifyNever(() => start(any()));
      },
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a stale answer, with no D.9 open, is ignored',
      build: build,
      act: (cubit) => cubit.replaceAnswered(true),
      expect: () => <UploadFlowState>[],
    );
  });

  group('beginFor (what the list says)', () {
    blocTest<UploadFlowCubit, UploadFlowState>(
      'a loaded list with a passport upload and a full attachment list '
      'disables both and carries the server maximum',
      build: build,
      act: (cubit) => cubit.beginFor(
        DocumentsState.loaded(
          status: DocumentsStatus(
            complete: true,
            maxAttachments: 2,
            attachments: [
              for (var i = 1; i <= 2; i++)
                StoredDocument(
                  id: i,
                  type: DocumentType.attachment,
                  fileName: 'a$i.pdf',
                  kind: FileKind.pdf,
                ),
            ],
          ),
          uploads: const [
            UploadJob(
              id: 1,
              type: DocumentType.passport,
              fileName: 'p.jpg',
              state: UploadJobUploading(),
            ),
          ],
        ),
      ),
      expect: () => [
        const UploadFlowState.typePicker(
          disabled: {DocumentType.passport, DocumentType.attachment},
          maxAttachments: 2,
        ),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a list that is not loaded disables nothing',
      build: build,
      act: (cubit) => cubit.beginFor(const DocumentsState.loading()),
      expect: () => [const UploadFlowState.typePicker(disabled: {})],
    );
  });

  group("skipReplace (the preview's Replace)", () {
    blocTest<UploadFlowCubit, UploadFlowState>(
      'goes straight to D.3',
      build: build,
      act: (cubit) =>
          cubit.skipReplace(DocumentType.passport, currentName: 'old.jpg'),
      expect: () => [
        const UploadFlowState.sourcePicker(
          type: DocumentType.passport,
          currentName: 'old.jpg',
        ),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'an attachment keeps no current name: only the passport is replaced',
      build: build,
      act: (cubit) =>
          cubit.skipReplace(DocumentType.attachment, currentName: 'old.pdf'),
      expect: () => [
        const UploadFlowState.sourcePicker(type: DocumentType.attachment),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'is ignored while a sheet is open',
      build: build,
      act: (cubit) => cubit
        ..begin({})
        ..skipReplace(DocumentType.passport),
      expect: () => [const UploadFlowState.typePicker(disabled: {})],
    );
  });

  group('choosing a source', () {
    UploadFlowCubit atSource([String? currentName]) =>
        build()..skipReplace(DocumentType.passport, currentName: currentName);

    blocTest<UploadFlowCubit, UploadFlowState>(
      'dismissing D.3 returns to idle, and begin works again',
      build: atSource,
      act: (cubit) async {
        await cubit.sourceChosen(null);
        cubit.begin({});
      },
      expect: () => [
        const UploadFlowState.idle(),
        const UploadFlowState.typePicker(disabled: {}),
      ],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a picked file starts the upload under its type',
      setUp: () {
        picks(const Picked(_secretFile));
        starts(UploadStartResult.started);
      },
      build: () => atSource('old.jpg'),
      act: (cubit) => cubit.sourceChosen(PickSource.files),
      expect: () => [
        const UploadFlowState.picking(type: DocumentType.passport),
        const UploadFlowState.started(type: DocumentType.passport),
      ],
      verify: (_) {
        verify(
          () => pick(
            const PickDocumentParams(
              PickSource.files,
              DocumentType.passport,
              currentName: 'old.jpg',
            ),
          ),
        ).called(1);
        verify(
          () => start(
            const StartUploadParams(DocumentType.passport, _secretFile),
          ),
        ).called(1);
      },
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'no connection: offline',
      setUp: () {
        picks(const Picked(_secretFile));
        starts(UploadStartResult.offline);
      },
      build: atSource,
      act: (cubit) => cubit.sourceChosen(PickSource.camera),
      skip: 1,
      expect: () => [const UploadFlowState.offline()],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a job already running there: back to idle, nothing more',
      setUp: () {
        picks(const Picked(_secretFile));
        starts(UploadStartResult.busy);
      },
      build: atSource,
      act: (cubit) => cubit.sourceChosen(PickSource.photos),
      skip: 1,
      expect: () => [const UploadFlowState.idle()],
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a refused file: rejected, with the reason and the name; nothing is '
      'started',
      setUp: () => picks(const Rejected(TooBig(20), 'big.pdf')),
      build: atSource,
      act: (cubit) => cubit.sourceChosen(PickSource.files),
      skip: 1,
      expect: () => [
        const UploadFlowState.rejected(
          rejection: TooBig(20),
          name: 'big.pdf',
        ),
      ],
      verify: (_) => verifyNever(() => start(any())),
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'a denied permission: accessDenied with the source and the type',
      setUp: () => picks(const AccessDenied(PickSource.camera)),
      build: atSource,
      act: (cubit) => cubit.sourceChosen(PickSource.camera),
      skip: 1,
      expect: () => [
        const UploadFlowState.accessDenied(
          source: PickSource.camera,
          type: DocumentType.passport,
        ),
      ],
      verify: (_) => verifyNever(() => start(any())),
    );

    blocTest<UploadFlowCubit, UploadFlowState>(
      'leaving the picker without a file: idle, nothing is started',
      setUp: () => picks(const PickCancelled()),
      build: atSource,
      act: (cubit) => cubit.sourceChosen(PickSource.files),
      skip: 1,
      expect: () => [const UploadFlowState.idle()],
      verify: (_) => verifyNever(() => start(any())),
    );

    test(
      'a double answer picks once, and begin is ignored meanwhile',
      () async {
        final gate = Completer<PickResult>();
        when(
          () => pick(any()),
        ).thenAnswer((_) async => Right(await gate.future));
        starts(UploadStartResult.started);
        final cubit = atSource();

        final first = cubit.sourceChosen(PickSource.files);
        await cubit.sourceChosen(PickSource.files);
        cubit
          ..begin({})
          ..skipReplace(DocumentType.attachment);
        expect(
          cubit.state,
          const UploadFlowState.picking(type: DocumentType.passport),
        );

        gate.complete(const PickCancelled());
        await first;

        verify(() => pick(any())).called(1);
        expect(cubit.state, const UploadFlowState.idle());
        await cubit.close();
      },
    );
  });

  group('the resting states accept a new start', () {
    for (final (name, setup) in <(String, void Function())>[
      ('rejected', () => picks(const Rejected(UnsupportedType(), 'x.txt'))),
      ('accessDenied', () => picks(const AccessDenied(PickSource.photos))),
      (
        'offline',
        () {
          picks(const Picked(_secretFile));
          starts(UploadStartResult.offline);
        },
      ),
      (
        'started',
        () {
          picks(const Picked(_secretFile));
          starts(UploadStartResult.started);
        },
      ),
    ]) {
      test('begin after $name opens D.2 again', () async {
        setup();
        final cubit = build()..skipReplace(DocumentType.passport);
        await cubit.sourceChosen(PickSource.files);
        expect(cubit.state.isOpen, isFalse);
        expect(cubit.state, isNot(const UploadFlowIdle()));

        cubit.begin({});

        expect(cubit.state, const UploadFlowState.typePicker(disabled: {}));
        await cubit.close();
      });
    }

    test('skipReplace after a rejection opens D.3', () async {
      picks(const Rejected(UnsupportedType(), 'x.txt'));
      final cubit = build()..skipReplace(DocumentType.passport);
      await cubit.sourceChosen(PickSource.files);

      cubit.skipReplace(DocumentType.attachment);

      expect(
        cubit.state,
        const UploadFlowState.sourcePicker(type: DocumentType.attachment),
      );
      await cubit.close();
    });
  });

  test('closing during a pick: a file that arrives is discarded once and '
      'never started', () async {
    final gate = Completer<PickResult>();
    when(
      () => pick(any()),
    ).thenAnswer((_) async => Right(await gate.future));
    final cubit = build()..skipReplace(DocumentType.passport);
    final answer = cubit.sourceChosen(PickSource.files);
    await cubit.close();

    gate.complete(const Picked(_secretFile));
    await answer;

    verify(() => discard(_secretFile)).called(1);
    verifyNever(() => start(any()));
  });

  test('closing during a pick: a refusal or a cancel has nothing to '
      'discard', () async {
    for (final result in <PickResult>[
      const Rejected(UnsupportedType(), 'x.txt'),
      const PickCancelled(),
      const AccessDenied(PickSource.camera),
    ]) {
      final gate = Completer<PickResult>();
      when(
        () => pick(any()),
      ).thenAnswer((_) async => Right(await gate.future));
      final cubit = build()..skipReplace(DocumentType.passport);
      final answer = cubit.sourceChosen(PickSource.files);
      await cubit.close();

      gate.complete(result);
      await answer;
    }

    verifyNever(() => discard(any()));
    verifyNever(() => start(any()));
  });

  test(
    'an open cubit never discards a picked file: the store owns it',
    () async {
      picks(const Picked(_secretFile));
      starts(UploadStartResult.started);
      final cubit = build()..skipReplace(DocumentType.passport);

      await cubit.sourceChosen(PickSource.files);

      verifyNever(() => discard(any()));
      await cubit.close();
    },
  );

  group('D.7: access denied (spec 007 US8)', () {
    Future<UploadFlowCubit> denied({
      PickSource source = PickSource.camera,
      DocumentType type = DocumentType.passport,
      String? currentName,
    }) async {
      picks(AccessDenied(source));
      final cubit = build()..skipReplace(type, currentName: currentName);
      await cubit.sourceChosen(source);
      expect(
        cubit.state,
        UploadFlowState.accessDenied(
          source: source,
          type: type,
          currentName: currentName,
        ),
      );
      return cubit;
    }

    test('choose a file instead: the Files pick runs for the same type and '
        'the upload starts', () async {
      final cubit = await denied(type: DocumentType.attachment);
      picks(const Picked(_secretFile));
      starts(UploadStartResult.started);
      final states = <UploadFlowState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.chooseFileInstead();
      await pumpEventQueue();
      await subscription.cancel();

      expect(states, [
        const UploadFlowState.picking(type: DocumentType.attachment),
        const UploadFlowState.started(type: DocumentType.attachment),
      ]);
      verify(
        () => pick(
          const PickDocumentParams(PickSource.files, DocumentType.attachment),
        ),
      ).called(1);
      verify(
        () => start(
          const StartUploadParams(DocumentType.attachment, _secretFile),
        ),
      ).called(1);
      await cubit.close();
    });

    test('choose a file instead keeps the replace answer: the current name '
        'goes to the pick', () async {
      final cubit = await denied(
        source: PickSource.photos,
        currentName: 'old.jpg',
      );
      picks(const PickCancelled());

      await cubit.chooseFileInstead();

      verify(
        () => pick(
          const PickDocumentParams(
            PickSource.files,
            DocumentType.passport,
            currentName: 'old.jpg',
          ),
        ),
      ).called(1);
      expect(cubit.state, const UploadFlowState.idle());
      await cubit.close();
    });

    test(
      'choose a file instead can end like any pick: a refusal shows D.6',
      () async {
        final cubit = await denied();
        picks(const Rejected(UnsupportedType(), 'x.txt'));

        await cubit.chooseFileInstead();

        expect(cubit.state, isA<UploadFlowRejected>());
        verifyNever(() => start(any()));
        await cubit.close();
      },
    );

    test('closed: back to idle, nothing is picked or started, and Upload '
        'works again', () async {
      final cubit = await denied();
      clearInteractions(pick);

      cubit.accessDeniedClosed();
      expect(cubit.state, const UploadFlowState.idle());

      cubit.begin({});
      expect(cubit.state, const UploadFlowState.typePicker(disabled: {}));
      verifyNever(() => pick(any()));
      verifyNever(() => start(any()));
      await cubit.close();
    });

    test('stale calls are ignored outside accessDenied', () async {
      final cubit = build();
      await cubit.chooseFileInstead();
      cubit.accessDeniedClosed();
      expect(cubit.state, const UploadFlowState.idle());

      cubit.begin({});
      await cubit.chooseFileInstead();
      cubit.accessDeniedClosed();
      expect(cubit.state, const UploadFlowState.typePicker(disabled: {}));

      verifyNever(() => pick(any()));
      await cubit.close();
    });

    test(
      'a second "choose a file" answer while the pick runs is ignored',
      () async {
        final cubit = await denied();
        final gate = Completer<PickResult>();
        when(
          () => pick(any()),
        ).thenAnswer((_) async => Right(await gate.future));

        clearInteractions(pick);

        final first = cubit.chooseFileInstead();
        await cubit.chooseFileInstead();
        cubit.accessDeniedClosed();
        expect(
          cubit.state,
          const UploadFlowState.picking(type: DocumentType.passport),
        );

        gate.complete(const PickCancelled());
        await first;
        verify(() => pick(any())).called(1);
        await cubit.close();
      },
    );

    test('after a close, the calls do nothing', () async {
      final cubit = await denied();
      await cubit.close();
      clearInteractions(pick);

      await cubit.chooseFileInstead();
      cubit.accessDeniedClosed();

      verifyNever(() => pick(any()));
    });

    test('the state prints no file name', () {
      expect(
        const UploadFlowState.accessDenied(
          source: PickSource.camera,
          type: DocumentType.passport,
          currentName: 'secret.jpg',
        ).toString(),
        isNot(contains('secret')),
      );
    });
  });

  test('the states print no file name', () {
    expect(
      const UploadFlowState.rejected(
        rejection: UnsupportedType(),
        name: 'secret.pdf',
      ).toString(),
      isNot(contains('secret')),
    );
    expect(
      const UploadFlowState.confirmReplace(
        type: DocumentType.passport,
        currentName: 'secret.jpg',
      ).toString(),
      isNot(contains('secret')),
    );
  });
}
