import 'package:apply_uni_app/app/dev/apply/apply_preview_catalogue.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_documents.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_entry.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_repository.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_samples.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/recovery/recovery_preview_stubs.dart';
import 'package:apply_uni_app/app/router/apply_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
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
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/watch_session_expiry_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_universities_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_details_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_programmes_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The world of one Apply screens entry (spec 006, T079): its own
/// selection (in memory), stub catalogue and stub apply repository, and
/// the real use cases and cubits over them, never from get_it.
///
/// The app's selection, session and caches are never read or changed: the
/// entry starts from [ApplyPreviewEntry]'s own selection, seeded here.
final class ApplyPreviewKit {
  /// Creates the kit for [entry] and seeds its selection and draft.
  ApplyPreviewKit(this.entry)
    : _catalogue = ApplyPreviewCatalogue(
        offerings: entry.offerings,
        dropped: entry.send == ApplyPreviewSend.gone
            ? const {ApplyPreviewSamples.droppedUniversityId}
            : const {},
        programmeGone: entry.programmeGone,
      ),
      _apply = ApplyPreviewRepository(send: entry.send, past: entry.past),
      _connectivityService = PreviewCatalogueConnectivity(
        entry.offline ? ConnectivityStatus.offline : ConnectivityStatus.online,
      ),
      _store = SelectionStore() {
    _selection = SelectionRepositoryImpl(_store);
    _seed();
  }

  /// The entry the kit is for.
  final ApplyPreviewEntry entry;

  final ApplyPreviewCatalogue _catalogue;
  final ApplyPreviewRepository _apply;
  final PreviewCatalogueConnectivity _connectivityService;
  final SelectionStore _store;
  late final SelectionRepositoryImpl _selection;

  // One of each: it keeps what it found for the session, as in the app.
  late final FindOfferingsUseCase _findOfferings = FindOfferingsUseCase(
    _catalogue,
  );
  late final WatchSelectionUseCase _watch = WatchSelectionUseCase(_selection);
  late final ClearSelectionUseCase _clear = ClearSelectionUseCase(_selection);
  late final RefreshSelectionUseCase _refresh = RefreshSelectionUseCase(
    _selection,
  );
  late final RemoveUniversityUseCase _remove = RemoveUniversityUseCase(
    _selection,
  );
  late final GetApplicationDraftUseCase _draft = GetApplicationDraftUseCase(
    _selection,
  );
  late final GetProgrammeLabelsUseCase _labels = GetProgrammeLabelsUseCase(
    _catalogue,
  );
  late final GetPastApplicationsUseCase _past = GetPastApplicationsUseCase(
    _apply,
  );
  late final GetConnectivityStatusUseCase _connectivity =
      GetConnectivityStatusUseCase(_connectivityService);

  /// Reads the app's country names: the app's bundle, as the app does, so
  /// the pickers show every country. Tests replace it, because the bundle
  /// is not served under a fake clock.
  @visibleForTesting
  static Future<CountryCatalog> Function() loadCountryNames = () =>
      CountryCatalog.load(rootBundle);

  late final LoadCountriesUseCase _countries = LoadCountriesUseCase(
    loadCountryNames,
  );

  /// The student the entry is signed in as (the form's account).
  Student get student => switch (entry.form) {
    ApplyPreviewForm.invalid => ApplyPreviewSamples.shortPhoneStudent,
    ApplyPreviewForm.phoneMissing => ApplyPreviewSamples.nameOnlyStudent,
    ApplyPreviewForm.countryNotListed => ApplyPreviewSamples.serbianStudent,
    _ => ApplyPreviewSamples.student,
  };

  /// What Sent shows: the entry's selection as it went out.
  SentApplication get sent => SentApplication(
    programmeName: ApplyPreviewSamples.computerScience,
    universities: ApplyPreviewSamples.selectionOf(entry.picked).universities,
  );

  void _seed() {
    if (entry.picked == 0 || entry.screen == ApplyPreviewScreen.sent) return;
    _selection.start(ApplyPreviewSamples.selectionOf(entry.picked));
    // Review reads the form's draft, which the form kept for this student.
    if (entry.screen == ApplyPreviewScreen.review) {
      _selection.saveDraft(
        const ApplicationDraft(
          ownerUserId: ApplyPreviewSamples.userId,
          fullName: 'Sample Student',
          phoneDigits: '1012345678',
          homeCountryIso: ApplyPreviewSamples.homeCountryIso,
        ),
      );
    }
  }

  /// The banner's connectivity: offline for the offline entries.
  ConnectivityCubit connectivityCubit() => ConnectivityCubit(
    watchConnectivity: WatchConnectivityUseCase(_connectivityService),
  );

  /// The entry's own session: a guest's, or the sample student's, so G.3
  /// and the guard-free routes never touch the app's session.
  AuthBloc authBloc() {
    final auth = PreviewAuthRepository();
    final preferences = PreviewPreferencesRepository();
    return AuthBloc(
      initial: entry.guest
          ? const AuthState.guest()
          : AuthState.authenticated(student: student),
      watchSessionExpiry: WatchSessionExpiryUseCase(auth),
      expireSession: ExpireSessionUseCase(auth, preferences),
      checkReturningStudent: CheckReturningStudentUseCase(auth),
      signOut: SignOutUseCase(auth, preferences),
      continueAsGuest: ContinueAsGuestUseCase(preferences),
    );
  }

  /// P.1's Apply (AP.1, AP.2).
  ApplyStarterCubit starterCubit() => ApplyStarterCubit(
    startSelection: StartSelectionUseCase(_selection, _catalogue),
    previewSwitch: PreviewSwitchUseCase(_selection, _findOfferings),
    switchProgramme: SwitchProgrammeUseCase(_selection),
    watchSelection: _watch,
  );

  /// The selection bar, U.7's card and AP.6's sheet.
  SelectionCubit selectionCubit() => SelectionCubit(
    watchSelection: _watch,
    removeUniversity: _remove,
    clearSelection: _clear,
    getLabels: _labels,
  );

  /// Pick universities (AP.3, AP.4).
  PickUniversitiesCubit pickCubit() => PickUniversitiesCubit(
    findOfferings: _findOfferings,
    toggleUniversity: ToggleUniversityUseCase(_selection),
    watchSelection: _watch,
    clearSelection: _clear,
    refreshSelection: _refresh,
    getConnectivity: _connectivity,
  );

  /// The form (AP.7, AP.8), filled as the real route fills it.
  ApplyFormCubit formCubit() => ApplyFormCubit(
    prefill: applicantPrefillOf(student),
    watchSelection: _watch,
    getDraft: _draft,
    saveDraft: SaveApplicationDraftUseCase(_selection),
    loadCountries: _countries,
    getApplyCountries: GetApplyCountriesUseCase(
      ApplyPreviewCountriesRepository(entry.countries),
    ),
  );

  /// Review (AP.9 – AP.12).
  ReviewCubit reviewCubit() => ReviewCubit(
    ownerUserId: student.userId,
    watchSelection: _watch,
    getDraft: _draft,
    submitApplication: SubmitApplicationUseCase(_apply, _connectivity),
    clearSelection: _clear,
    removeUniversity: _remove,
    findMissing: FindMissingUniversitiesUseCase(_catalogue),
    getLabels: _labels,
    findOfferings: _findOfferings,
    refreshSelection: _refresh,
    checkDuplicates: CheckDuplicatesUseCase(_past, _catalogue),
    findArrived: FindArrivedApplicationUseCase(_past),
    getProgramme: GetProgrammeUseCase(_catalogue),
    loadCountries: _countries,
    getDocumentsStatus: GetDocumentsStatusUseCase(
      ApplyPreviewDocumentsRepository(entry.documents),
    ),
  );

  /// P.1 (AP.1, AP.2), loading the entry's programme.
  ProgrammeDetailsCubit programmeCubit() => ProgrammeDetailsCubit(
    getProgramme: GetProgrammeUseCase(_catalogue),
    getOverview: GetExploreOverviewUseCase(_catalogue),
    getConnectivity: _connectivity,
  )..load(entry.programmeId).ignore();

  /// U.7 (AP.5, AP.6), loading the entry's university.
  UniversityDetailsCubit universityCubit() => UniversityDetailsCubit(
    getUniversities: GetUniversitiesUseCase(_catalogue),
    getDetails: GetUniversityDetailsUseCase(_catalogue),
    getProgrammes: GetUniversityProgrammesUseCase(_catalogue),
    getOverview: GetExploreOverviewUseCase(_catalogue),
    getConnectivity: _connectivity,
  )..load(entry.universityId, null).ignore();
}
