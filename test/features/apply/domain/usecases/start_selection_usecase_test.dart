import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_mocks.dart';
import '../../apply_samples.dart';

void main() {
  late SelectionRepositoryImpl selection;
  late MockCatalogueRepository catalogue;
  late StartSelectionUseCase useCase;

  setUp(() {
    selection = SelectionRepositoryImpl(SelectionStore());
    catalogue = MockCatalogueRepository();
    useCase = StartSelectionUseCase(selection, catalogue);
    when(() => catalogue.getUniversity(any())).thenAnswer(
      (invocation) async => Right(
        UniversityFound(
          University(
            id: invocation.positionalArguments.first as int,
            name: 'Listed ${invocation.positionalArguments.first}',
            country: 'Malaysia',
            logoUrl: Uri.parse('https://x.test/logo.png'),
          ),
        ),
      ),
    );
  });

  List<int> ids() => [
    for (final o in selection.current!.universities) o.universityId,
  ];

  test('no selection: starts one with the programme at its university, '
      "with the list's details (US1 #1)", () async {
    final programme = ApplySamples.programme();
    expect(await useCase(programme), StartOutcome.started);
    final current = selection.current!;
    expect(current.subject, programme);
    expect(current.startUniversityId, 1);
    final offering = current.universities.single;
    expect(offering.programme, programme);
    expect(offering.universityName, 'Listed 1');
    expect(offering.location, 'Malaysia');
    expect(offering.isListed, isTrue);
  });

  test('same programme at another university: added (US1 #5)', () async {
    await useCase(ApplySamples.programme());
    expect(
      await useCase(
        ApplySamples.programme(
          id: 50,
          universityId: 4,
          name:
              'diploma in '
              'ACCOUNTING ',
        ),
      ),
      StartOutcome.added,
    );
    expect(ids(), [1, 4]);
    expect(selection.current!.startUniversityId, 1);
  });

  test('its university already picked: nothing changes', () async {
    await useCase(ApplySamples.programme());
    expect(
      await useCase(ApplySamples.programme(id: 30)),
      StartOutcome.alreadyIn,
    );
    expect(ids(), [1]);
  });

  test('at 5: nothing is added (US1 #5)', () async {
    selection.start(ApplySamples.selection([1, 2, 3, 4, 5]));
    expect(
      await useCase(ApplySamples.programme(id: 60, universityId: 6)),
      StartOutcome.limitReached,
    );
    expect(ids(), [1, 2, 3, 4, 5]);
    verifyNever(() => catalogue.getUniversity(any()));
  });

  test('another programme selected: nothing changes (AP.2 asks)', () async {
    await useCase(ApplySamples.programme());
    expect(
      await useCase(
        ApplySamples.programme(
          id: 70,
          universityId: 2,
          name:
              'Diploma in '
              'Accountancy',
        ),
      ),
      StartOutcome.differentProgramme,
    );
    // Same name, other level: another programme too.
    expect(
      await useCase(
        ApplySamples.programme(id: 71, universityId: 2, levelId: 5),
      ),
      StartOutcome.differentProgramme,
    );
    // Same name and level in another department: another programme too
    // (research R16).
    expect(
      await useCase(
        ApplySamples.programme(id: 72, universityId: 2, departmentId: 30),
      ),
      StartOutcome.differentProgramme,
    );
    expect(ids(), [1]);
  });

  test('programme 45 (department 6) selected, programme 1784 (same name '
      'and level, department 30) opened: asks first (AP.2)', () async {
    const name = 'Bachelor of Science (Honours) in Computer Science';
    expect(
      await useCase(
        ApplySamples.programme(
          id: 45,
          name: name,
          levelId: 5,
          departmentId: 6,
        ),
      ),
      StartOutcome.started,
    );
    expect(
      await useCase(
        ApplySamples.programme(
          id: 1784,
          universityId: 19,
          name: name,
          levelId: 5,
          departmentId: 30,
        ),
      ),
      StartOutcome.differentProgramme,
    );
    expect(ids(), [1]);
  });

  test("a university the list doesn't have: unlisted, its own name", () async {
    when(
      () => catalogue.getUniversity(37),
    ).thenAnswer((_) async => const Right(UniversityNotFound()));
    await useCase(
      ApplySamples.programme(universityId: 37, universityName: 'Uni 37'),
    );
    final offering = selection.current!.universities.single;
    expect(offering.isListed, isFalse);
    expect(offering.universityName, 'Uni 37');
    expect(offering.logoUrl, isNull);
  });

  test("the list can't be read: still starts, with the name only", () async {
    when(
      () => catalogue.getUniversity(any()),
    ).thenAnswer((_) async => const Left(Failure.network()));
    expect(await useCase(ApplySamples.programme()), StartOutcome.started);
    final offering = selection.current!.universities.single;
    expect(offering.universityName, 'جامعة APU');
    expect(offering.location, isNull);
  });
}
