import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_arrived_application_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../apply_mocks.dart';
import '../../apply_samples.dart';

PastApplication _past(
  String id, {
  String? name = 'Diploma in Accounting',
  List<int> universities = const [1, 2],
}) => PastApplication(
  id: id,
  programmeId: 29,
  programmeName: name,
  universityIds: universities,
);

void main() {
  late MockGetPastApplicationsUseCase getPast;
  late FindArrivedApplicationUseCase useCase;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    getPast = MockGetPastApplicationsUseCase();
    useCase = FindArrivedApplicationUseCase(getPast);
  });

  void loads(List<PastApplication> records) => when(
    () => getPast(any()),
  ).thenAnswer((_) async => Right(records));

  final selection = ApplySamples.selection([1, 2]);

  test('a new record with the name that covers every selected university '
      '→ true', () async {
    loads([
      _past('new', universities: [1, 2, 7]),
    ]);
    expect(await useCase(selection, {'old'}), isTrue);
  });

  test('the name is compared as the duplicate check does', () async {
    loads([_past('new', name: ' DIPLOMA in  accounting')]);
    expect(await useCase(selection, const {}), isTrue);
  });

  test('a record already in the baseline never counts (an older '
      'application)', () async {
    loads([_past('old')]);
    expect(await useCase(selection, {'old'}), isFalse);
  });

  test('a new record covering only some of the universities → false', () async {
    loads([
      _past('new', universities: [1]),
    ]);
    expect(await useCase(selection, const {}), isFalse);
  });

  test('a new record with another name → false; a missing name too', () async {
    loads([_past('a', name: 'Diploma in Business'), _past('b', name: null)]);
    expect(await useCase(selection, const {}), isFalse);
  });

  test('an old record does not hide a new one', () async {
    loads([_past('old'), _past('new')]);
    expect(await useCase(selection, {'old'}), isTrue);
  });

  test('no records → false', () async {
    loads(const []);
    expect(await useCase(selection, const {}), isFalse);
  });

  test('a load failure → false', () async {
    when(
      () => getPast(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    expect(await useCase(selection, const {}), isFalse);
  });

  test('a load that throws → false', () async {
    when(() => getPast(any())).thenThrow(StateError('bug'));
    expect(await useCase(selection, const {}), isFalse);
  });
}
