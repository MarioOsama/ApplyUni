import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_universities_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_details_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_programmes_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'catalogue_status.dart';
export 'university_details_state.dart';

/// A university's details and its Programmes section (U.7; spec 005 US4,
/// research R8).
///
/// The header comes from the cached universities list, so it shows at
/// once when U.7 opens from a list (FR-017); the section then loads in
/// place. It starts on the level passed along, or on every level when the
/// university has nothing at it (FR-016). A level chosen afterwards is the
/// student's: none at it shows the section's empty line.
///
/// Offline with the university known, the header stays and the section
/// shows its offline line; with nothing known, the whole screen is offline
/// (U.16). The visible levels, for the level sheet, load beside the rest
/// and never hold it up.
class UniversityDetailsCubit extends Cubit<UniversityDetailsState> {
  /// Creates the cubit.
  UniversityDetailsCubit({
    required GetUniversitiesUseCase getUniversities,
    required GetUniversityDetailsUseCase getDetails,
    required GetUniversityProgrammesUseCase getProgrammes,
    required GetExploreOverviewUseCase getOverview,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getUniversities = getUniversities,
       _getDetails = getDetails,
       _getProgrammes = getProgrammes,
       _getOverview = getOverview,
       _getConnectivity = getConnectivity,
       super(const UniversityDetailsState());

  /// How many programmes the section lists.
  static const int sectionSize = 3;

  final GetUniversitiesUseCase _getUniversities;
  final GetUniversityDetailsUseCase _getDetails;
  final GetUniversityProgrammesUseCase _getProgrammes;
  final GetExploreOverviewUseCase _getOverview;
  final GetConnectivityStatusUseCase _getConnectivity;

  int? _universityId;
  int? _startLevelId;

  // Until the section has loaded once at the level passed along, a retry
  // must try that level again with its fallback to every level (FR-016).
  bool _fallbackPending = true;

  // Each load takes a new number; a reply for an older one is dropped.
  int _generation = 0;

  /// Opens university [universityId] (null: an id that isn't a number,
  /// U.10) with its section on [levelId].
  Future<void> load(int? universityId, int? levelId) async {
    _universityId = universityId;
    _startLevelId = levelId;
    _fallbackPending = true;
    final generation = ++_generation;
    if (universityId == null) {
      return emit(
        const UniversityDetailsState(status: CatalogueStatus.notFound),
      );
    }
    emit(
      UniversityDetailsState(
        levels: state.levels,
        section: ProgrammesSection(levelId: levelId),
      ),
    );
    unawaited(_loadLevels());
    final offline = await _isOffline();
    if (!_isCurrent(generation)) return;
    final list = await _getUniversities(const RefreshParams());
    if (!_isCurrent(generation)) return;
    switch (list) {
      case Left(:final value):
        return emit(_failed(offline ? const Failure.network() : value));
      case Right(:final value):
        final university = _find(value, universityId);
        if (university == null) {
          return emit(state.copyWith(status: CatalogueStatus.notFound));
        }
        emit(
          state.copyWith(
            status: CatalogueStatus.success,
            university: university,
          ),
        );
        if (offline) return emit(_sectionFailed(const Failure.network()));
        await _loadSection(generation);
    }
  }

  /// Shows the section at [levelId], or every level for null.
  Future<void> selectLevel(int? levelId) async {
    final section = state.section;
    if (state.university == null) return;
    if (!_fallbackPending && levelId == section.levelId) return;
    _fallbackPending = false;
    final generation = ++_generation;
    emit(
      state.copyWith(
        section: ProgrammesSection(levelId: levelId),
        refreshFailure: null,
      ),
    );
    if (await _isOffline()) {
      if (_isCurrent(generation)) emit(_sectionFailed(const Failure.network()));
      return;
    }
    if (!_isCurrent(generation)) return;
    await _loadSection(generation);
  }

  /// "Try again": the whole screen when the university isn't known, else
  /// only the section.
  Future<void> retry() async {
    if (state.university == null) return load(_universityId, _startLevelId);
    final generation = ++_generation;
    emit(
      state.copyWith(
        section: ProgrammesSection(levelId: state.section.levelId),
        refreshFailure: null,
      ),
    );
    if (await _isOffline()) {
      if (_isCurrent(generation)) emit(_sectionFailed(const Failure.network()));
      return;
    }
    if (!_isCurrent(generation)) return;
    await _loadSection(generation);
  }

  /// Pull to refresh: reloads the university and the section from the
  /// server (US1 #7). What is on screen stays while it runs, and stays if
  /// it fails, with [UniversityDetailsState.refreshFailure] set. The
  /// returned future ends when the reload does.
  Future<void> refresh() async {
    final universityId = _universityId;
    if (state.university == null || universityId == null) {
      return load(universityId, _startLevelId);
    }
    final generation = ++_generation;
    if (state.levels.isEmpty) unawaited(_loadLevels());
    final list = await _getUniversities(const RefreshParams(refresh: true));
    if (!_isCurrent(generation)) return;
    switch (list) {
      case Left(:final value):
        return emit(state.copyWith(refreshFailure: value));
      case Right(:final value):
        final university = _find(value, universityId);
        if (university == null) {
          return emit(state.copyWith(status: CatalogueStatus.notFound));
        }
        emit(state.copyWith(university: university, refreshFailure: null));
    }
    final shown = switch (state.section.status) {
      CatalogueStatus.success || CatalogueStatus.empty => true,
      _ => false,
    };
    await _loadSection(generation, keepOnFailure: shown);
  }

  Future<void> _loadSection(
    int generation, {
    bool keepOnFailure = false,
  }) async {
    final universityId = _universityId;
    if (universityId == null) return;
    if (_fallbackPending) {
      final details = await _getDetails(
        UniversityDetailsParams(
          universityId: universityId,
          levelId: _startLevelId,
        ),
      );
      if (!_isCurrent(generation)) return;
      switch (details) {
        case Left(:final value):
          emit(_sectionFailure(value, keepOnFailure: keepOnFailure));
        case Right(value: null):
          emit(state.copyWith(status: CatalogueStatus.notFound));
        case Right(value: final details?):
          _fallbackPending = false;
          emit(_sectionLoaded(details.programmes, details.startLevelId));
      }
      return;
    }
    final levelId = state.section.levelId;
    final page = await _getProgrammes(
      UniversityProgrammesParams(universityId: universityId, levelId: levelId),
    );
    if (!_isCurrent(generation)) return;
    emit(switch (page) {
      Left(:final value) => _sectionFailure(
        value,
        keepOnFailure: keepOnFailure,
      ),
      Right(:final value) => _sectionLoaded(value, levelId),
    });
  }

  Future<void> _loadLevels() async {
    final overview = await _getOverview(const RefreshParams());
    if (isClosed) return;
    if (overview case Right(:final value)) {
      emit(state.copyWith(levels: value.levels));
    }
  }

  Future<bool> _isOffline() async {
    final connectivity = await _getConnectivity(const NoParams());
    if (connectivity case Right(value: ConnectivityStatus.offline)) {
      return true;
    }
    return false;
  }

  bool _isCurrent(int generation) => !isClosed && generation == _generation;

  static University? _find(List<University> universities, int id) {
    for (final university in universities) {
      if (university.id == id) return university;
    }
    return null;
  }

  UniversityDetailsState _sectionLoaded(ProgrammePage page, int? levelId) =>
      state.copyWith(
        section: ProgrammesSection(
          status: page.total == 0 || page.items.isEmpty
              ? CatalogueStatus.empty
              : CatalogueStatus.success,
          levelId: levelId,
          items: page.items.take(sectionSize).toList(),
          total: page.total,
        ),
        refreshFailure: null,
      );

  // A failed pull keeps a section that was showing and reports the
  // failure in the banner instead.
  UniversityDetailsState _sectionFailure(
    Failure failure, {
    required bool keepOnFailure,
  }) => keepOnFailure
      ? state.copyWith(refreshFailure: failure)
      : _sectionFailed(failure);

  UniversityDetailsState _sectionFailed(Failure failure) => state.copyWith(
    section: state.section.copyWith(
      status: failure is NetworkFailure
          ? CatalogueStatus.offline
          : CatalogueStatus.failure,
      items: const [],
      total: 0,
      failure: failure is NetworkFailure ? const Failure.network() : failure,
    ),
  );

  UniversityDetailsState _failed(Failure failure) => state.copyWith(
    status: failure is NetworkFailure
        ? CatalogueStatus.offline
        : CatalogueStatus.failure,
    failure: failure is NetworkFailure ? const Failure.network() : failure,
  );
}
