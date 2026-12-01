import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/submit_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../auth/auth_api_harness.dart';
import 'apply_fixtures.dart';
import 'apply_mocks.dart';
import 'apply_samples.dart';

/// The real stack from the HTTP layer up (data source, repository, send use
/// case, Review's cubit), fed with the captured `apply_country_code_400` and
/// `apply_country_code_200` (spec 006 T109, research R17).
void main() {
  late AuthApiHarness api;
  late SelectionRepositoryImpl selection;
  late ReviewCubit cubit;

  const draft = ApplicationDraft(
    ownerUserId: 'user-1',
    fullName: 'Layla Hassan',
    phoneDigits: '1012345678',
    homeCountryIso: 'JO',
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      FindOfferingsParams(
        subject: ApplySamples.programme(),
        startUniversityId: 1,
      ),
    );
    registerFallbackValue(ApplySamples.selection());
  });

  setUp(() {
    api = AuthApiHarness();
    when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
    selection = SelectionRepositoryImpl(SelectionStore())
      ..start(ApplySamples.selection([1, 2, 3]))
      ..saveDraft(draft);
    final online = MockGetConnectivityStatusUseCase();
    when(
      () => online(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    final apply = ApplyRepositoryImpl(
      remote: ApplyRemoteDataSource(api.client),
      logger: MockAppLogger(),
      applicationsChanged: ApplicationsChangedNotifier(),
    );
    final getLabels = MockGetProgrammeLabelsUseCase();
    when(getLabels.call).thenAnswer((_) async => ProgrammeLabels.none);
    final findOfferings = MockFindOfferingsUseCase();
    when(() => findOfferings.cached(any())).thenReturn(const []);
    final checkDuplicates = MockCheckDuplicatesUseCase();
    when(
      () => checkDuplicates(any()),
    ).thenAnswer((_) async => DuplicateCheck.unchecked);
    cubit = ReviewCubit(
      ownerUserId: 'user-1',
      watchSelection: WatchSelectionUseCase(selection),
      getDraft: GetApplicationDraftUseCase(selection),
      submitApplication: SubmitApplicationUseCase(apply, online),
      clearSelection: ClearSelectionUseCase(selection),
      removeUniversity: RemoveUniversityUseCase(selection),
      findMissing: MockFindMissingUniversitiesUseCase(),
      getLabels: getLabels,
      findOfferings: findOfferings,
      refreshSelection: RefreshSelectionUseCase(selection),
      checkDuplicates: checkDuplicates,
      findArrived: MockFindArrivedApplicationUseCase(),
      getProgramme: programmeStillListed(),
      loadCountries: ApplySamples.loadCountries(),
      getDocumentsStatus: documentsComplete(),
    );
  });

  tearDown(() async {
    await cubit.close();
    await api.dispose();
  });

  test(
    'the 400 "Unknown country code" sends the student back to the form '
    'with the country marked; the selection and the draft are kept',
    () async {
      api.adapter.enqueue(applyResponse('apply_country_code_400'));

      await cubit.send();

      expect(cubit.state.backToForm, {ApplyField.country});
      expect(cubit.state.status, ReviewStatus.ready);
      expect(selection.current?.count, 3);
      expect(selection.draft, draft);
    },
  );

  test('the request carries the picked country, not the phone’s', () async {
    api.adapter.enqueue(applyResponse('apply_country_code_200'));

    await cubit.send();

    expect(cubit.state.status, ReviewStatus.sent);
    final body = api.adapter.requests.single.data as Map<String, Object?>;
    expect(body['countryCode'], 'JO');
  });
}
