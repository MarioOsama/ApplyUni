import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_programme_labels_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_mocks.dart';

const _levels = [Level(id: 6, nameEn: 'Diploma', nameAr: 'دبلومه')];
const _fields = [
  Field(
    id: 1,
    key: 'accounting',
    displayName: 'Accounting',
    departmentIds: [1],
  ),
];

void main() {
  late MockCatalogueRepository catalogue;
  late GetProgrammeLabelsUseCase useCase;

  setUp(() {
    catalogue = MockCatalogueRepository();
    useCase = GetProgrammeLabelsUseCase(catalogue);
  });

  test("gives the catalogue's levels and fields", () async {
    when(() => catalogue.getLevels()).thenAnswer((_) async => right(_levels));
    when(() => catalogue.getFields()).thenAnswer((_) async => right(_fields));
    expect(
      await useCase(),
      const ProgrammeLabels(levels: _levels, fields: _fields),
    );
  });

  test('a list that fails to load is empty; nothing throws', () async {
    when(
      () => catalogue.getLevels(),
    ).thenAnswer((_) async => left(const NetworkFailure()));
    when(() => catalogue.getFields()).thenAnswer((_) async => right(_fields));
    expect(await useCase(), const ProgrammeLabels(fields: _fields));

    when(() => catalogue.getLevels()).thenAnswer((_) async => right(_levels));
    when(
      () => catalogue.getFields(),
    ).thenAnswer((_) async => left(const NetworkFailure()));
    expect(await useCase(), const ProgrammeLabels(levels: _levels));
  });
}
