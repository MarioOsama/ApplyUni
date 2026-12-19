import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/discard_picked_file_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockPicker extends Mock implements DocumentPicker {}

const _file = PickedFile(
  name: 'a.jpg',
  lengthInBytes: 1,
  kind: FileKind.jpg,
  path: '/a.jpg',
);

void main() {
  setUpAll(() => registerFallbackValue(_file));

  test('asks the picker to discard the file and returns Right', () async {
    final picker = _MockPicker();
    when(() => picker.discard(any())).thenAnswer((_) async {});

    final answer = await DiscardPickedFileUseCase(picker)(_file);

    expect(answer, const Right<Object, Unit>(unit));
    verify(() => picker.discard(_file)).called(1);
  });
}
