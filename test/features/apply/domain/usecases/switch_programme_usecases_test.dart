// PreviewSwitchUseCase and SwitchProgrammeUseCase (spec 006 US3, T051).
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/entities/switch_preview.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/preview_switch_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/switch_programme_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../apply_mocks.dart';
import '../../apply_samples.dart';

/// "Diploma in Business Admin" at [universityId].
Programme _business(int universityId, {int? id}) => ApplySamples.programme(
  id: id ?? 300 + universityId,
  universityId: universityId,
  universityName: 'University $universityId',
  name: 'Diploma in Business Admin',
);

/// University [universityId] offering Business Admin.
Offering _offers(int universityId) =>
    ApplySamples.offering(universityId, programme: _business(universityId));

void main() {
  late SelectionRepositoryImpl selection;
  late MockFindOfferingsUseCase findOfferings;
  late PreviewSwitchUseCase preview;
  late SwitchProgrammeUseCase switchProgramme;

  setUpAll(() {
    registerFallbackValue(
      FindOfferingsParams(subject: _business(1), startUniversityId: 1),
    );
  });

  setUp(() {
    selection = SelectionRepositoryImpl(SelectionStore());
    findOfferings = MockFindOfferingsUseCase();
    preview = PreviewSwitchUseCase(selection, findOfferings);
    switchProgramme = SwitchProgrammeUseCase(selection);
    when(() => findOfferings.cached(any())).thenReturn(null);
  });

  void offeredAt(List<int> universityIds) {
    when(() => findOfferings(any())).thenAnswer(
      (_) async => Right([for (final id in universityIds) _offers(id)]),
    );
  }

  List<int> ids(List<Offering> offerings) => [
    for (final o in offerings) o.universityId,
  ];

  Future<SwitchPreview> previewOf(Programme programme) async =>
      (await preview(programme)).getOrElse((f) => throw StateError('$f'))!;

  group('PreviewSwitchUseCase', () {
    test('the independent test: Accounting at 1, 2, 3; Business Admin '
        'opened at 1, offered only there: 1 kept, 2 and 3 removed, none '
        'added (US3 #1)', () async {
      selection.start(ApplySamples.selection([1, 2, 3]));
      offeredAt([1, 7]);
      final result = await previewOf(_business(1));
      expect(result.newSubject, _business(1));
      expect(ids(result.kept), [1]);
      expect(ids(result.removed), [2, 3]);
      expect(result.added, isNull);
      verify(
        () => findOfferings(
          FindOfferingsParams(subject: _business(1), startUniversityId: 1),
        ),
      ).called(1);
    });

    test("kept universities carry the new programme's record, so the "
        'switched selection names it', () async {
      selection.start(ApplySamples.selection([1, 2]));
      offeredAt([2, 1]);
      final result = await previewOf(_business(1));
      expect(ids(result.kept), [1, 2], reason: 'in the order picked');
      for (final o in result.kept) {
        expect(ProgrammeKey.of(o.programme), ProgrammeKey.of(_business(1)));
      }
      expect(result.kept.first, _offers(1));
    });

    test('opened at a university not picked, with room: it is added', () async {
      selection.start(ApplySamples.selection([1, 2, 3]));
      offeredAt([2, 9]);
      final result = await previewOf(_business(9));
      expect(ids(result.kept), [2]);
      expect(ids(result.removed), [1, 3]);
      expect(result.added, _offers(9));
    });

    test('nothing kept: the university it was opened at is added', () async {
      selection.start(ApplySamples.selection([1, 2]));
      offeredAt([9]);
      final result = await previewOf(_business(9));
      expect(result.kept, isEmpty);
      expect(ids(result.removed), [1, 2]);
      expect(result.added, _offers(9));
    });

    test('5 kept: no room, nothing added', () async {
      selection.start(ApplySamples.selection([1, 2, 3, 4, 5]));
      offeredAt([1, 2, 3, 4, 5, 9]);
      final result = await previewOf(_business(9));
      expect(ids(result.kept), [1, 2, 3, 4, 5]);
      expect(result.removed, isEmpty);
      expect(result.added, isNull);
    });

    test('4 kept, 1 removed: room for the one it was opened at', () async {
      selection.start(ApplySamples.selection([1, 2, 3, 4, 5]));
      offeredAt([1, 2, 3, 4, 9]);
      final result = await previewOf(_business(9));
      expect(ids(result.kept), [1, 2, 3, 4]);
      expect(ids(result.removed), [5]);
      expect(result.added, _offers(9));
    });

    test("the search missed the university it was opened at: P.1's record "
        'stands in', () async {
      selection.start(ApplySamples.selection([1]));
      offeredAt([]);
      final result = await previewOf(_business(9));
      expect(result.added?.programme, _business(9));
      expect(result.added?.isListed, isFalse);
    });

    test(
      'the search fails: what was found earlier this session is used',
      () async {
        selection.start(ApplySamples.selection([1, 2]));
        when(
          () => findOfferings(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
        when(() => findOfferings.cached(any())).thenReturn([_offers(2)]);
        final result = await previewOf(_business(2));
        expect(ids(result.kept), [2]);
        expect(ids(result.removed), [1]);
      },
    );

    test(
      'the search fails and nothing was found before: its failure',
      () async {
        selection.start(ApplySamples.selection([1, 2]));
        when(
          () => findOfferings(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
        expect(
          await preview(_business(2)),
          const Left<Failure, SwitchPreview?>(
            NetworkFailure(),
          ),
        );
        expect(selection.current, ApplySamples.selection([1, 2]));
      },
    );

    test('no selection, or the same programme: nothing to switch, no '
        'search', () async {
      expect(await preview(_business(1)), const Right<Failure, Null>(null));
      selection.start(ApplySamples.selection([1]));
      expect(
        await preview(ApplySamples.programme(id: 77, universityId: 4)),
        const Right<Failure, Null>(null),
      );
      verifyNever(() => findOfferings(any()));
    });

    test('the same name and level in another department is another '
        'programme: a switch is previewed (research R16)', () async {
      selection.start(ApplySamples.selection([1, 2]));
      final otherDepartment = ApplySamples.programme(
        id: 1784,
        universityId: 19,
        departmentId: 30,
      );
      when(() => findOfferings(any())).thenAnswer(
        (_) async => Right([
          ApplySamples.offering(19, programme: otherDepartment),
        ]),
      );
      final result = await previewOf(otherDepartment);
      expect(ids(result.removed), [1, 2]);
      expect(result.added?.universityId, 19);
    });

    test(
      'the selection was cleared during the search: nothing to switch',
      () async {
        selection.start(ApplySamples.selection([1]));
        when(() => findOfferings(any())).thenAnswer((_) async {
          selection.clear();
          return Right([_offers(1)]);
        });
        expect(await preview(_business(1)), const Right<Failure, Null>(null));
      },
    );

    test('previewing changes nothing', () async {
      selection.start(ApplySamples.selection([1, 2, 3]));
      offeredAt([1]);
      await preview(_business(1));
      expect(selection.current, ApplySamples.selection([1, 2, 3]));
    });
  });

  group('SwitchProgrammeUseCase', () {
    test('the subject becomes the new programme at the kept universities, '
        'and the removed count comes back (US3 #2)', () async {
      selection.start(ApplySamples.selection([1, 2, 3]));
      offeredAt([1]);
      final removed = switchProgramme(await previewOf(_business(1)));
      expect(removed, 2);
      final current = selection.current!;
      expect(current.subject, _business(1));
      expect(current.startUniversityId, 1);
      expect(ids(current.universities), [1]);
      expect(current.universities.single, _offers(1));
    });

    test('the added university goes in last and becomes the start', () async {
      selection.start(ApplySamples.selection([1, 2, 3]));
      offeredAt([3, 2, 9]);
      final removed = switchProgramme(await previewOf(_business(9)));
      expect(removed, 1);
      expect(ids(selection.current!.universities), [2, 3, 9]);
      expect(selection.current!.startUniversityId, 9);
    });

    test('no room: the start is the university it was opened at, even '
        'though it is not picked', () async {
      selection.start(ApplySamples.selection([1, 2, 3, 4, 5]));
      offeredAt([1, 2, 3, 4, 5]);
      expect(switchProgramme(await previewOf(_business(9))), 0);
      expect(ids(selection.current!.universities), [1, 2, 3, 4, 5]);
      expect(selection.current!.startUniversityId, 9);
    });

    test('the form draft stays', () async {
      selection
        ..start(ApplySamples.selection([1, 2]))
        ..saveDraft(
          const ApplicationDraft(
            ownerUserId: 'u1',
            fullName: 'Sara Ali',
            phoneDigits: '1012345678',
          ),
        );
      offeredAt([1]);
      switchProgramme(await previewOf(_business(1)));
      expect(selection.draft?.fullName, 'Sara Ali');
    });

    test('a preview with nothing at all changes nothing', () {
      selection.start(ApplySamples.selection([1]));
      final removed = switchProgramme(
        SwitchPreview(
          newSubject: _business(1),
          kept: const [],
          removed: [ApplySamples.offering(1)],
        ),
      );
      expect(removed, 1);
      expect(selection.current, ApplySamples.selection([1]));
    });
  });
}
