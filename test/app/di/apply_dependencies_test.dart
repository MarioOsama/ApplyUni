import 'package:apply_uni_app/app/di/apply_dependencies.dart';
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_countries_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/apply_countries_repository.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/apply_repository.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/check_duplicates_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_arrived_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_missing_universities_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_apply_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_past_applications_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_programme_labels_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/preview_switch_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/save_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/submit_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/switch_programme_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/toggle_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/apply/apply_mocks.dart';
import '../../features/apply/apply_samples.dart';
import '../../helpers/mocks.dart';

const _prefill = ApplicantPrefill(
  ownerUserId: 'user-1',
  fullName: 'Layla',
  countryIso: 'EG',
  phoneDigits: '1012345678',
);

void main() {
  late GetIt locator;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    locator = GetIt.asNewInstance();
    final env = Env.fromMap(const {
      'FLAVOR': 'dev',
      'API_BASE_URL': 'https://api.example.com',
    }, expected: Flavor.dev);
    registerCoreDependencies(
      locator,
      env,
      await SharedPreferences.getInstance(),
    );
    registerNetworkDependencies(locator, env);
    registerConnectivityDependencies(locator);
    registerCatalogueDependencies(locator);
    // Auth's, which the form reads; the real one reads an asset.
    locator
      ..registerLazySingleton<LoadCountriesUseCase>(
        MockLoadCountriesUseCase.new,
      )
      // Documents', which Review's documents step reads (spec 007 US10); the
      // real one comes with registerDocumentsDependencies.
      ..registerLazySingleton<GetDocumentsStatusUseCase>(
        MockGetDocumentsStatusUseCase.new,
      );
    registerApplyDependencies(locator);
  });

  tearDown(() => locator.reset());

  test('the store and repository are one instance each', () {
    expect(
      identical(locator<SelectionStore>(), locator<SelectionStore>()),
      isTrue,
    );
    expect(locator<SelectionRepository>(), isA<SelectionRepositoryImpl>());
    expect(
      identical(locator<SelectionRepository>(), locator<SelectionRepository>()),
      isTrue,
    );
  });

  test('every use case resolves; FindOfferings is one instance (it keeps '
      'what it found, R15)', () {
    expect(locator<StartSelectionUseCase>(), isNotNull);
    expect(locator<ToggleUniversityUseCase>(), isNotNull);
    expect(locator<RemoveUniversityUseCase>(), isNotNull);
    expect(locator<WatchSelectionUseCase>(), isNotNull);
    expect(locator<ClearSelectionUseCase>(), isNotNull);
    expect(locator<RefreshSelectionUseCase>(), isNotNull);
    expect(locator<GetProgrammeLabelsUseCase>(), isNotNull);
    expect(locator<PreviewSwitchUseCase>(), isNotNull);
    expect(locator<SwitchProgrammeUseCase>(), isNotNull);
    expect(
      identical(
        locator<FindOfferingsUseCase>(),
        locator<FindOfferingsUseCase>(),
      ),
      isTrue,
    );
  });

  test('each screen gets its own cubit', () async {
    final a = locator<PickUniversitiesCubit>();
    final b = locator<PickUniversitiesCubit>();
    expect(identical(a, b), isFalse);
    final c = locator<ApplyStarterCubit>();
    final d = locator<ApplyStarterCubit>();
    expect(identical(c, d), isFalse);
    final e = locator<SelectionCubit>();
    final f = locator<SelectionCubit>();
    expect(identical(e, f), isFalse);
    await Future.wait([
      a.close(),
      b.close(),
      c.close(),
      d.close(),
      e.close(),
      f.close(),
    ]);
  });

  test('the send: data source, repository and use cases resolve (US4)', () {
    expect(locator<ApplyRepository>(), isA<ApplyRepositoryImpl>());
    expect(
      identical(locator<ApplyRepository>(), locator<ApplyRepository>()),
      isTrue,
    );
    expect(locator<SubmitApplicationUseCase>(), isNotNull);
    expect(locator<FindMissingUniversitiesUseCase>(), isNotNull);
    expect(locator<GetApplicationDraftUseCase>(), isNotNull);
    expect(locator<SaveApplicationDraftUseCase>(), isNotNull);
  });

  test("the server's countries: one repository for the session, a lazy use "
      'case, and the cleaner holds the repository as a scope (R17)', () {
    final repository = locator<ApplyCountriesRepository>();
    expect(repository, isA<ApplyCountriesRepositoryImpl>());
    expect(repository, isA<UserDataScope>());
    expect(identical(repository, locator<ApplyCountriesRepository>()), isTrue);
    expect(
      identical(
        locator<GetApplyCountriesUseCase>(),
        locator<GetApplyCountriesUseCase>(),
      ),
      isTrue,
    );
  });

  test('the duplicate warning: its use cases resolve (US5)', () {
    expect(locator<GetPastApplicationsUseCase>(), isNotNull);
    expect(locator<CheckDuplicatesUseCase>(), isNotNull);
    expect(locator<FindArrivedApplicationUseCase>(), isNotNull);
  });

  test("the form's and Review's cubits take the signed-in student, one "
      'per screen', () async {
    final a = locator<ApplyFormCubit>(param1: _prefill);
    final b = locator<ApplyFormCubit>(param1: _prefill);
    expect(identical(a, b), isFalse);
    expect(a.state.ownerUserId, 'user-1');
    // The draft belongs to a selection.
    locator<SelectionRepository>()
      ..start(ApplySamples.selection())
      ..saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla',
          phoneDigits: '1012345678',
        ),
      );
    final mine = locator<ReviewCubit>(param1: 'user-1');
    final other = locator<ReviewCubit>(param1: 'user-2');
    expect(identical(mine, other), isFalse);
    expect(mine.state.draft, isNotNull);
    expect(other.state.draft, isNull);
    await Future.wait([a.close(), b.close(), mine.close(), other.close()]);
  });

  test('signing out clears the selection; expiry keeps it (R5)', () async {
    final repository = locator<SelectionRepository>()
      ..start(ApplySamples.selection());
    await locator<UserDataCleaner>().sessionExpired();
    expect(repository.current, isNotNull);
    await locator<UserDataCleaner>().signedOut();
    expect(repository.current, isNull);
  });
}
