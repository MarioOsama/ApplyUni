import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/check_duplicates_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_mocks.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';

PastApplication _past(
  int id, {
  String? name = 'Diploma in Accounting',
  int programmeId = 29,
  List<int> universities = const [1],
}) => PastApplication(
  id: id,
  items: [
    for (final universityId in universities)
      PastApplicationItem(
        programmeId: programmeId,
        programmeName: name,
        universityId: universityId,
      ),
  ],
);

void main() {
  late MockGetPastApplicationsUseCase getPast;
  late MockCatalogueRepository catalogue;
  late CheckDuplicatesUseCase useCase;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    getPast = MockGetPastApplicationsUseCase();
    catalogue = MockCatalogueRepository();
    useCase = CheckDuplicatesUseCase(getPast, catalogue);
    // By default the catalogue doesn't know any programme.
    when(
      () => catalogue.getProgramme(any(), refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => const Right(ProgrammeNotFound()));
  });

  void loads(List<PastApplication> records) => when(
    () => getPast(any()),
  ).thenAnswer((_) async => Right(records));

  void programmeIsAtLevel(int id, int levelId) =>
      when(
        () => catalogue.getProgramme(id, refresh: any(named: 'refresh')),
      ).thenAnswer(
        (_) async => Right(
          ProgrammeFound(
            ApplySamples.programme(id: id, levelId: levelId),
            null,
          ),
        ),
      );

  test('an application with the same name contributes all its universities, '
      'selected or not', () async {
    loads([
      _past(1, universities: [1, 7]),
    ]);

    final check = await useCase(ApplySamples.selection([1, 2]));

    expect(check.checked, isTrue);
    // 7 is not selected yet: the student may add it from Review, and the
    // caller intersects with the selection at that time.
    expect(check.alreadyApplied, {1, 7});
  });

  test('case and spacing in the name are ignored', () async {
    loads([
      _past(1, name: '  diploma   IN accounting '),
    ]);
    expect((await useCase(ApplySamples.selection())).alreadyApplied, {1});
  });

  test('another name does not count; a missing name neither', () async {
    loads([
      _past(1, name: 'Diploma in Business'),
      _past(2, name: null),
    ]);
    expect((await useCase(ApplySamples.selection())).alreadyApplied, isEmpty);
  });

  test('a record whose universities are all unselected still contributes '
      'its ids', () async {
    loads([
      _past(1, universities: [5, 6]),
    ]);
    final check = await useCase(ApplySamples.selection([1, 2]));
    expect(check.checked, isTrue);
    expect(check.alreadyApplied, {5, 6});
  });

  test('records add up: each university once', () async {
    loads([
      _past(1, universities: [1]),
      _past(2, universities: [1, 2]),
    ]);
    final check = await useCase(ApplySamples.selection([1, 2, 3]));
    expect(check.alreadyApplied, {1, 2});
    final other = await useCase(ApplySamples.selection([3]));
    expect(other.alreadyApplied, {1, 2});
  });

  group('the level, through the catalogue', () {
    test('a programme at another level does not count', () async {
      loads([_past(1, programmeId: 40)]);
      programmeIsAtLevel(40, 3);
      expect((await useCase(ApplySamples.selection())).alreadyApplied, isEmpty);
    });

    test('a programme at the same level counts', () async {
      loads([_past(1, programmeId: 40)]);
      programmeIsAtLevel(40, 6);
      expect((await useCase(ApplySamples.selection())).alreadyApplied, {1});
    });

    test('a failed lookup: the name decides', () async {
      loads([_past(1, programmeId: 40)]);
      when(
        () => catalogue.getProgramme(40, refresh: any(named: 'refresh')),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      expect((await useCase(ApplySamples.selection())).alreadyApplied, {1});
    });

    test('a lookup that throws: the name decides', () async {
      loads([_past(1, programmeId: 40)]);
      when(
        () => catalogue.getProgramme(40, refresh: any(named: 'refresh')),
      ).thenThrow(StateError('bug'));
      expect((await useCase(ApplySamples.selection())).alreadyApplied, {1});
    });

    test('a programme the catalogue does not have: the name decides', () async {
      loads([_past(1, programmeId: 40)]);
      expect((await useCase(ApplySamples.selection())).alreadyApplied, {1});
    });

    test(
      "the level is checked per item, with each item's own programme",
      () async {
        loads([
          PastApplication(
            id: 1,
            items: const [
              PastApplicationItem(
                programmeId: 40,
                programmeName: 'Diploma in Accounting',
                universityId: 1,
              ),
              PastApplicationItem(
                programmeId: 41,
                programmeName: 'Diploma in Accounting',
                universityId: 2,
              ),
            ],
          ),
        ]);
        programmeIsAtLevel(40, 6);
        programmeIsAtLevel(41, 3);
        expect((await useCase(ApplySamples.selection([1, 2]))).alreadyApplied, {
          1,
        });
      },
    );

    test('items of one application with different names: only the matching '
        'item counts', () async {
      loads([
        PastApplication(
          id: 1,
          items: const [
            PastApplicationItem(
              programmeId: 40,
              programmeName: 'Diploma in Accounting',
              universityId: 1,
            ),
            PastApplicationItem(
              programmeId: 41,
              programmeName: 'Diploma in Business',
              universityId: 2,
            ),
            PastApplicationItem(
              programmeId: 42,
              programmeName: null,
              universityId: 3,
            ),
          ],
        ),
      ]);
      expect(
        (await useCase(ApplySamples.selection([1, 2, 3]))).alreadyApplied,
        {1},
      );
    });

    test('each distinct programme id is looked up once', () async {
      loads([
        _past(1, programmeId: 40),
        _past(2, programmeId: 40, universities: [2]),
        _past(3, programmeId: 41),
      ]);
      programmeIsAtLevel(40, 6);
      programmeIsAtLevel(41, 6);
      await useCase(ApplySamples.selection([1, 2]));
      verify(
        () => catalogue.getProgramme(40, refresh: any(named: 'refresh')),
      ).called(1);
      verify(
        () => catalogue.getProgramme(41, refresh: any(named: 'refresh')),
      ).called(1);
    });

    test('a record with another name is not looked up', () async {
      loads([_past(1, name: 'Other', programmeId: 40)]);
      await useCase(ApplySamples.selection());
      verifyNever(
        () => catalogue.getProgramme(any(), refresh: any(named: 'refresh')),
      );
    });

    test('a level mismatch drops all the ids of that record, selected or '
        'not', () async {
      loads([
        _past(1, programmeId: 40, universities: [1, 9]),
      ]);
      programmeIsAtLevel(40, 3);
      expect((await useCase(ApplySamples.selection())).alreadyApplied, isEmpty);
    });
  });

  test('seenRecordIds holds every record loaded, matching or not', () async {
    loads([
      _past(1),
      _past(2, name: 'Other'),
      _past(3, universities: [9]),
    ]);
    final check = await useCase(ApplySamples.selection());
    expect(check.seenRecordIds, {1, 2, 3});
    expect(check.alreadyApplied, {1, 9});
  });

  test('no past applications: checked, nothing marked, empty baseline', () {
    loads(const []);
    return expectLater(
      useCase(ApplySamples.selection()),
      completion(
        const DuplicateCheck(
          alreadyApplied: {},
          checked: true,
          seenRecordIds: {},
        ),
      ),
    );
  });

  test('a load failure → unchecked', () async {
    when(
      () => getPast(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    expect(await useCase(ApplySamples.selection()), DuplicateCheck.unchecked);
  });

  test('a load that throws → unchecked, never an error', () async {
    when(() => getPast(any())).thenThrow(StateError('bug'));
    expect(await useCase(ApplySamples.selection()), DuplicateCheck.unchecked);
  });

  test('unchecked is the empty, unchecked value', () {
    expect(DuplicateCheck.unchecked.checked, isFalse);
    expect(DuplicateCheck.unchecked.alreadyApplied, isEmpty);
    expect(DuplicateCheck.unchecked.seenRecordIds, isEmpty);
  });

  group('the time limit', () {
    test('is 5 seconds', () {
      expect(CheckDuplicatesUseCase.timeLimit, const Duration(seconds: 5));
    });

    // testWidgets runs in a fake-time zone: pump advances the clock, so the
    // 5 s limit costs no real time (fake_async is not a direct dependency).
    testWidgets('a list slower than that → unchecked', (tester) async {
      final slow = Completer<Either<Failure, List<PastApplication>>>();
      when(() => getPast(any())).thenAnswer((_) => slow.future);
      DuplicateCheck? result;
      unawaited(useCase(ApplySamples.selection()).then((c) => result = c));

      await tester.pump(const Duration(seconds: 4));
      expect(result, isNull);
      await tester.pump(const Duration(seconds: 2));
      expect(result, DuplicateCheck.unchecked);
    });

    testWidgets('a catalogue lookup that makes it slower than that → '
        'unchecked', (tester) async {
      loads([_past(1, programmeId: 40)]);
      final slow = Completer<Either<Failure, ProgrammeLookup>>();
      when(
        () => catalogue.getProgramme(40, refresh: any(named: 'refresh')),
      ).thenAnswer((_) => slow.future);
      DuplicateCheck? result;
      unawaited(useCase(ApplySamples.selection()).then((c) => result = c));

      await tester.pump(const Duration(seconds: 6));
      expect(result, DuplicateCheck.unchecked);
    });

    testWidgets('a list that answers in time is used', (tester) async {
      when(() => getPast(any())).thenAnswer(
        (_) => Future.delayed(
          const Duration(seconds: 3),
          () => Right([_past(1)]),
        ),
      );
      DuplicateCheck? result;
      unawaited(useCase(ApplySamples.selection()).then((c) => result = c));

      await tester.pump(const Duration(seconds: 4));
      expect(result?.checked, isTrue);
      expect(result?.alreadyApplied, {1});
    });
  });
}
