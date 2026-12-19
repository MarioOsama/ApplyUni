import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_repository_impl.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/check_duplicates_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_arrived_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_past_applications_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../auth/auth_api_harness.dart';
import '../../../catalogue/catalogue_mocks.dart';
import '../../apply_fixtures.dart';
import '../../apply_samples.dart';

const _accounting = 'Diploma in Accounting';
const _business = 'Bachelor of Business Administration (Hons)';

/// A selection of [name] at [levelId], started at the first university.
Selection _selection(String name, int levelId, List<int> universities) {
  final subject = ApplySamples.programme(
    name: name,
    levelId: levelId,
    universityId: universities.first,
  );
  return Selection(
    subject: subject,
    startUniversityId: universities.first,
    universities: [
      for (final id in universities)
        ApplySamples.offering(
          id,
          programme: ApplySamples.programme(
            id: 1000 + id,
            name: name,
            levelId: levelId,
            universityId: id,
          ),
        ),
    ],
  );
}

/// The real stack from the HTTP layer up (data source, repository, past
/// applications and the checks), fed with the captured `mine_three_200`:
/// applications 8, 7 and 6 (spec 006 T092, research R16).
void main() {
  late AuthApiHarness api;
  late MockCatalogueRepository catalogue;
  late GetPastApplicationsUseCase getPast;
  late CheckDuplicatesUseCase check;
  late FindArrivedApplicationUseCase findArrived;

  setUp(() {
    api = AuthApiHarness();
    when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
    catalogue = MockCatalogueRepository();
    // The catalogue knows no programme unless a test says so: the name
    // decides.
    when(
      () => catalogue.getProgramme(any(), refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => const Right(ProgrammeNotFound()));
    getPast = GetPastApplicationsUseCase(
      ApplyRepositoryImpl(
        remote: ApplyRemoteDataSource(api.client),
        logger: MockAppLogger(),
        applicationsChanged: ApplicationsChangedNotifier(),
      ),
    );
    check = CheckDuplicatesUseCase(getPast, catalogue);
    findArrived = FindArrivedApplicationUseCase(getPast);
    api.adapter.enqueue(applyResponse('mine_three_200'));
  });

  tearDown(() => api.dispose());

  test('mine_three_200 marks exactly the universities of "Diploma in '
      'Accounting" (1 and 7), not the business degree\'s (3 and 11)', () async {
    final found = await check(_selection(_accounting, 6, [1, 7, 3, 11, 2]));

    expect(found.checked, isTrue);
    expect(found.alreadyApplied, {1, 7});
    expect(found.seenRecordIds, {8, 7, 6});
  });

  test('the business degree marks 3 and 11 only', () async {
    final found = await check(_selection(_business, 6, [3, 11, 1]));

    expect(found.alreadyApplied, {3, 11});
  });

  test('a programme of another name marks nothing, but the baseline is '
      'still kept', () async {
    final found = await check(_selection('Diploma in Law', 6, [1, 3]));

    expect(found.alreadyApplied, isEmpty);
    expect(found.seenRecordIds, {8, 7, 6});
  });

  test('the catalogue level is checked per item: an item whose programme '
      'is at another level does not count', () async {
    // Programme 29 (university 1) is a diploma; 272 (university 7) is
    // recorded at another level.
    for (final (id, level) in [(29, 6), (272, 3)]) {
      when(
        () => catalogue.getProgramme(id, refresh: any(named: 'refresh')),
      ).thenAnswer(
        (_) async => Right(
          ProgrammeFound(
            ApplySamples.programme(id: id, levelId: level),
            null,
          ),
        ),
      );
    }

    final found = await check(_selection(_accounting, 6, [1, 7]));

    expect(found.alreadyApplied, {1});
  });

  test('the lost-reply check opens Sent for an application it has not '
      'seen, and not for the ones in the baseline', () async {
    final selection = _selection(_accounting, 6, [1, 7]);
    // The baseline held 7 and 6 only: 8 (Diploma in Accounting at 1 and 7)
    // arrived since.
    expect(await findArrived(selection, {7, 6}), isTrue);

    api.adapter.enqueue(applyResponse('mine_three_200'));
    expect(await findArrived(selection, {8, 7, 6}), isFalse);
  });

  test('the lost-reply check needs every selected university', () async {
    final selection = _selection(_accounting, 6, [1, 7, 2]);
    expect(await findArrived(selection, {7, 6}), isFalse);
  });
}
