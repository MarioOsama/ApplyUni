import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_countries_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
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
import 'package:get_it/get_it.dart';

/// Registers the apply feature (spec 006): the selection, the search for
/// the universities offering a programme, switching programme, the draft,
/// the send and past applications (US1 – US4).
///
/// Runs after the catalogue, whose repository it reads, after auth, whose
/// country list the form reads, and after core's `UserDataCleaner`, which
/// drops the selection and the draft on sign-out (research R5; CLAUDE.md
/// §4: the app layer composes the features).
///
/// The form's and Review's cubits take the signed-in student, which the
/// route reads from `AuthBloc` (T049): the form its prefill, Review its
/// user id.
void registerApplyDependencies(GetIt sl) {
  final store = SelectionStore();
  sl
    // One store for the app: the selection lives as long as the process
    // (FR-009).
    ..registerSingleton<SelectionStore>(store)
    ..registerLazySingleton<SelectionRepository>(
      () => SelectionRepositoryImpl(sl()),
    )
    // A singleton: it keeps what it found per programme for the session
    // (research R15).
    ..registerLazySingleton<FindOfferingsUseCase>(
      () => FindOfferingsUseCase(sl()),
    )
    ..registerLazySingleton<StartSelectionUseCase>(
      () => StartSelectionUseCase(sl(), sl()),
    )
    ..registerLazySingleton<ToggleUniversityUseCase>(
      () => ToggleUniversityUseCase(sl()),
    )
    ..registerLazySingleton<RemoveUniversityUseCase>(
      () => RemoveUniversityUseCase(sl()),
    )
    ..registerLazySingleton<WatchSelectionUseCase>(
      () => WatchSelectionUseCase(sl()),
    )
    ..registerLazySingleton<ClearSelectionUseCase>(
      () => ClearSelectionUseCase(sl()),
    )
    ..registerLazySingleton<RefreshSelectionUseCase>(
      () => RefreshSelectionUseCase(sl()),
    )
    ..registerLazySingleton<GetProgrammeLabelsUseCase>(
      () => GetProgrammeLabelsUseCase(sl()),
    )
    ..registerLazySingleton<GetApplicationDraftUseCase>(
      () => GetApplicationDraftUseCase(sl()),
    )
    ..registerLazySingleton<SaveApplicationDraftUseCase>(
      () => SaveApplicationDraftUseCase(sl()),
    )
    ..registerLazySingleton<ApplyRemoteDataSource>(
      () => ApplyRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ApplyRepository>(
      () => ApplyRepositoryImpl(
        remote: sl(),
        logger: sl(),
        applicationsChanged: sl(),
      ),
    )
    // A singleton: it keeps the server's countries for the session
    // (research R17).
    ..registerLazySingleton<ApplyCountriesRepository>(
      () => ApplyCountriesRepositoryImpl(remote: sl(), logger: sl()),
    )
    ..registerLazySingleton<GetApplyCountriesUseCase>(
      () => GetApplyCountriesUseCase(sl()),
    )
    ..registerLazySingleton<SubmitApplicationUseCase>(
      () => SubmitApplicationUseCase(sl(), sl()),
    )
    ..registerLazySingleton<GetPastApplicationsUseCase>(
      () => GetPastApplicationsUseCase(sl()),
    )
    ..registerLazySingleton<CheckDuplicatesUseCase>(
      () => CheckDuplicatesUseCase(sl(), sl()),
    )
    ..registerLazySingleton<FindArrivedApplicationUseCase>(
      () => FindArrivedApplicationUseCase(sl()),
    )
    ..registerLazySingleton<FindMissingUniversitiesUseCase>(
      () => FindMissingUniversitiesUseCase(sl()),
    )
    ..registerLazySingleton<PreviewSwitchUseCase>(
      () => PreviewSwitchUseCase(sl(), sl()),
    )
    ..registerLazySingleton<SwitchProgrammeUseCase>(
      () => SwitchProgrammeUseCase(sl()),
    )
    ..registerFactory<ApplyStarterCubit>(
      () => ApplyStarterCubit(
        startSelection: sl(),
        previewSwitch: sl(),
        switchProgramme: sl(),
        watchSelection: sl(),
      ),
    )
    ..registerFactory<PickUniversitiesCubit>(
      () => PickUniversitiesCubit(
        findOfferings: sl(),
        toggleUniversity: sl(),
        watchSelection: sl(),
        clearSelection: sl(),
        refreshSelection: sl(),
        getConnectivity: sl(),
      ),
    )
    ..registerFactory<SelectionCubit>(
      () => SelectionCubit(
        watchSelection: sl(),
        removeUniversity: sl(),
        clearSelection: sl(),
        getLabels: sl(),
      ),
    )
    ..registerFactoryParam<ApplyFormCubit, ApplicantPrefill, void>(
      (prefill, _) => ApplyFormCubit(
        prefill: prefill,
        watchSelection: sl(),
        getDraft: sl(),
        saveDraft: sl(),
        loadCountries: sl(),
        getApplyCountries: sl(),
      ),
    )
    // The param is the signed-in student's user id.
    ..registerFactoryParam<ReviewCubit, String, void>(
      (ownerUserId, _) => ReviewCubit(
        ownerUserId: ownerUserId,
        watchSelection: sl(),
        getDraft: sl(),
        submitApplication: sl(),
        clearSelection: sl(),
        removeUniversity: sl(),
        findMissing: sl(),
        getLabels: sl(),
        findOfferings: sl(),
        refreshSelection: sl(),
        checkDuplicates: sl(),
        findArrived: sl(),
        getProgramme: sl(),
        loadCountries: sl(),
        getDocumentsStatus: sl(),
      ),
    );
  sl<UserDataCleaner>()
    ..register(store)
    // The list is dropped on sign-out and kept on expiry; the cleaner needs
    // the instance, so it is built here.
    ..register(sl<ApplyCountriesRepository>() as UserDataScope);
}
