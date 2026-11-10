import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_entry.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_samples.dart';
import 'package:apply_uni_app/app/dev/recovery/recovery_preview_stubs.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/watch_session_expiry_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_field_results_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_universities_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_details_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_programmes_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The blocs of one Catalogue screens entry (spec 005, T074): the real
/// use cases, cubits and blocs over [PreviewCatalogueRepository], never
/// from get_it, so nothing reaches the server or the app's session cache.
final class CataloguePreviewKit {
  /// Creates the kit for [entry].
  CataloguePreviewKit(this.entry)
    : _repository = PreviewCatalogueRepository(
        entry.reply,
        offline: entry.offline,
      ),
      _connectivityService = PreviewCatalogueConnectivity(
        entry.offline ? ConnectivityStatus.offline : ConnectivityStatus.online,
      );

  /// The entry the blocs are for.
  final CataloguePreviewEntry entry;

  final PreviewCatalogueRepository _repository;
  final PreviewCatalogueConnectivity _connectivityService;

  GetConnectivityStatusUseCase get _connectivity =>
      GetConnectivityStatusUseCase(_connectivityService);
  GetExploreOverviewUseCase get _overview =>
      GetExploreOverviewUseCase(_repository);
  GetUniversitiesUseCase get _universities =>
      GetUniversitiesUseCase(_repository);
  GetUniversityProgrammesUseCase get _programmes =>
      GetUniversityProgrammesUseCase(_repository);

  /// The banner's connectivity: offline for the offline entries.
  ConnectivityCubit connectivityCubit() => ConnectivityCubit(
    watchConnectivity: WatchConnectivityUseCase(_connectivityService),
  );

  /// A guest's `AuthBloc` of the entry's own, for G.3: the app's session
  /// never changes.
  AuthBloc guestAuthBloc() {
    final auth = PreviewAuthRepository();
    final preferences = PreviewPreferencesRepository();
    return AuthBloc(
      initial: const AuthState.guest(),
      watchSessionExpiry: WatchSessionExpiryUseCase(auth),
      expireSession: ExpireSessionUseCase(auth, preferences),
      checkReturningStudent: CheckReturningStudentUseCase(auth),
      signOut: SignOutUseCase(auth, preferences),
      continueAsGuest: ContinueAsGuestUseCase(preferences),
    );
  }

  /// The screen's cubit or bloc, already loading as its route would.
  BlocBase<Object?> screenBloc() => switch (entry.screen) {
    PreviewScreen.explore => ExploreCubit(
      getOverview: _overview,
      getConnectivity: _connectivity,
    )..load().ignore(),
    PreviewScreen.fields => ExploreCubit(
      getOverview: _overview,
      getConnectivity: _connectivity,
    )..load(levelId: entry.levelId).ignore(),
    PreviewScreen.field =>
      FieldResultsCubit(
          getOverview: _overview,
          getFieldResults: GetFieldResultsUseCase(_repository),
          getConnectivity: _connectivity,
        )
        ..load(
          CataloguePreviewSamples.computingDepartmentId,
          entry.levelId,
        ).ignore(),
    PreviewScreen.universities => UniversitiesBloc(
      getUniversities: _universities,
      getConnectivity: _connectivity,
    )..add(const UniversitiesEvent.started()),
    PreviewScreen.university => UniversityDetailsCubit(
      getUniversities: _universities,
      getDetails: GetUniversityDetailsUseCase(_repository),
      getProgrammes: _programmes,
      getOverview: _overview,
      getConnectivity: _connectivity,
    )..load(entry.id, entry.levelId).ignore(),
    PreviewScreen.programmes =>
      UniversityProgrammesBloc(
        getUniversities: _universities,
        getProgrammes: _programmes,
        getOverview: _overview,
        getConnectivity: _connectivity,
      )..add(
        UniversityProgrammesEvent.started(
          universityId: entry.id,
          levelId: entry.levelId,
        ),
      ),
    PreviewScreen.programme || PreviewScreen.apply => ProgrammeDetailsCubit(
      getProgramme: GetProgrammeUseCase(_repository),
      getOverview: _overview,
      getConnectivity: _connectivity,
    )..load(entry.id).ignore(),
  };
}
