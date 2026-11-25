import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/pick_document_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockPicker extends Mock implements DocumentPicker {}

const _file = PickedFile(
  name: 'a.pdf',
  lengthInBytes: 1,
  kind: FileKind.pdf,
  path: '/a.pdf',
);

void main() {
  late _MockPicker picker;

  setUpAll(() {
    registerFallbackValue(PickSource.files);
    registerFallbackValue(DocumentType.passport);
  });

  setUp(() => picker = _MockPicker());

  group('PickDocumentUseCase', () {
    final results = <PickResult>[
      const Picked(_file),
      const Rejected(TooBig(1), 'big.pdf'),
      const AccessDenied(PickSource.camera),
      const PickCancelled(),
    ];
    for (final result in results) {
      test('returns Right(${result.runtimeType}) from the picker', () async {
        when(
          () => picker.pick(
            PickSource.files,
            DocumentType.attachment,
            currentName: 'old.pdf',
          ),
        ).thenAnswer((_) async => result);

        final answer = await PickDocumentUseCase(picker)(
          const PickDocumentParams(
            PickSource.files,
            DocumentType.attachment,
            currentName: 'old.pdf',
          ),
        );

        expect(answer, Right<Object, PickResult>(result));
        verify(
          () => picker.pick(
            PickSource.files,
            DocumentType.attachment,
            currentName: 'old.pdf',
          ),
        ).called(1);
      });
    }

    test('passes no current name when the slot is empty', () async {
      when(
        () => picker.pick(
          any(),
          any(),
          currentName: any(named: 'currentName'),
        ),
      ).thenAnswer((_) async => const PickCancelled());

      await PickDocumentUseCase(picker)(
        const PickDocumentParams(PickSource.photos, DocumentType.passport),
      );

      verify(
        () => picker.pick(
          PickSource.photos,
          DocumentType.passport,
        ),
      ).called(1);
    });
  });

  test('its params compare by value and print no file name', () {
    const params = PickDocumentParams(
      PickSource.camera,
      DocumentType.passport,
      currentName: 'secret.jpg',
    );
    expect(
      params,
      const PickDocumentParams(
        PickSource.camera,
        DocumentType.passport,
        currentName: 'secret.jpg',
      ),
    );
    expect(params.toString(), isNot(contains('secret')));
  });
}
