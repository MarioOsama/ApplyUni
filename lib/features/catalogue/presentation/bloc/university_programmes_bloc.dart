import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/event_transformers.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_universities_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_university_programmes_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_event.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'catalogue_status.dart';
export 'university_programmes_event.dart';
export 'university_programmes_state.dart';

/// Every programme at a university, a page at a time (P.2, P.3, P.7–P.9;
/// spec 005 US4, research R9).
///
/// The header comes from the cached universities list, so it shows while
/// the first page loads. The list starts on the level passed along, or
/// on every level when the university has nothing at it (US4 #4); a level
/// chosen afterwards is the student's, and none at it is P.3. Pages load
/// as the student scrolls, one at a time; the end is the last page or an
/// empty one. A next page that fails keeps the list and waits for its
/// "Try again" row.
///
/// Each first-page load takes a new number, and a reply for an older one
/// is dropped, so a slow page can't land after the level changed or a
/// pull started.
class UniversityProgrammesBloc
    extends Bloc<UniversityProgrammesEvent, UniversityProgrammesState> {
  /// Creates the bloc.
  UniversityProgrammesBloc({
    required GetUniversitiesUseCase getUniversities,
    required GetUniversityProgrammesUseCase getProgrammes,
    required GetExploreOverviewUseCase getOverview,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getUniversities = getUniversities,
       _getProgrammes = getProgrammes,
       _getOverview = getOverview,
       _getConnectivity = getConnectivity,
       super(const UniversityProgrammesState()) {
    on<UniversityProgrammesStarted>(_onStarted);
    on<UniversityProgrammesLevelChanged>(_onLevelChanged);
    on<UniversityProgrammesNextPageRequested>(
      _onNextPage,
      transformer: droppable(),
    );
    on<UniversityProgrammesRetried>(_onRetried);
    on<UniversityProgrammesRefreshed>(_onRefreshed);
    on<UniversityProgrammesLevelsLoaded>(
      (event, emit) => emit(state.copyWith(levels: event.levels)),
    );
  }

  final GetUniversitiesUseCase _getUniversities;
  final GetUniversityProgrammesUseCase _getProgrammes;
  final GetExploreOverviewUseCase _getOverview;
  final GetConnectivityStatusUseCase _getConnectivity;

  int? _universityId;

  // Until the first page has loaded once at the level passed along, a
  // retry tries that level again with its fallback to every level.
  bool _fallbackPending = true;

  int _generation = 0;

  Future<void> _onStarted(
    UniversityProgrammesStarted event,
    Emitter<UniversityProgrammesState> emit,
  ) async {
    _universityId = event.universityId;
    _fallbackPending = true;
    final generation = ++_generation;
    if (event.universityId == null) {
      return emit(
        const UniversityProgrammesState(status: CatalogueStatus.notFound),
      );
    }
    emit(
      UniversityProgrammesState(levels: state.levels, levelId: event.levelId),
    );
    _loadLevels();
    await _loadHeaderAndFirst(generation, emit);
  }

  Future<void> _onRetried(
    UniversityProgrammesRetried event,
    Emitter<UniversityProgrammesState> emit,
  ) async {
    final generation = ++_generation;
    emit(
      state.copyWith(
        status: CatalogueStatus.loading,
        failure: null,
        refreshFailure: null,
      ),
    );
    if (state.levels.isEmpty) _loadLevels();
    if (state.university == null) {
      return _loadHeaderAndFirst(generation, emit);
    }
    await _loadFirst(generation, emit);
  }

  Future<void> _onLevelChanged(
    UniversityProgrammesLevelChanged event,
    Emitter<UniversityProgrammesState> emit,
  ) async {
    if (state.university == null) return;
    if (!_fallbackPending && event.levelId == state.levelId) return;
    _fallbackPending = false;
    final generation = ++_generation;
    emit(state.reset(event.levelId));
    await _loadFirst(generation, emit);
  }

  Future<void> _onNextPage(
    UniversityProgrammesNextPageRequested event,
    Emitter<UniversityProgrammesState> emit,
  ) async {
    final universityId = _universityId;
    if (universityId == null || !state.hasMore) return;
    if (state.nextPageStatus == NextPageStatus.loading) return;
    if (state.nextPageStatus == NextPageStatus.failure && !event.retry) {
      return;
    }
    final generation = _generation;
    emit(state.copyWith(nextPageStatus: NextPageStatus.loading));
    final result = await _getProgrammes(
      UniversityProgrammesParams(
        universityId: universityId,
        levelId: state.levelId,
        page: state.page + 1,
      ),
    );
    if (!_isCurrent(generation)) return;
    emit(switch (result) {
      Left() => state.copyWith(nextPageStatus: NextPageStatus.failure),
      // An empty page is past the end: nothing more to ask for.
      Right(:final value) when value.items.isEmpty => state.copyWith(
        lastPage: state.page,
        nextPageStatus: NextPageStatus.idle,
      ),
      Right(:final value) => state.copyWith(
        items: [...state.items, ...value.items],
        page: value.page,
        lastPage: value.lastPage,
        nextPageStatus: NextPageStatus.idle,
      ),
    });
  }

  Future<void> _onRefreshed(
    UniversityProgrammesRefreshed event,
    Emitter<UniversityProgrammesState> emit,
  ) async {
    try {
      final universityId = _universityId;
      final generation = ++_generation;
      if (state.university == null || universityId == null) {
        emit(state.copyWith(status: CatalogueStatus.loading, failure: null));
        return await _loadHeaderAndFirst(generation, emit);
      }
      if (state.levels.isEmpty) _loadLevels();
      final shown = switch (state.status) {
        CatalogueStatus.success || CatalogueStatus.empty => true,
        _ => false,
      };
      final list = await _getUniversities(const RefreshParams(refresh: true));
      if (!_isCurrent(generation)) return;
      switch (list) {
        case Left(:final value) when shown:
          return emit(state.copyWith(refreshFailure: value));
        case Left(:final value):
          return emit(state.withFailure(value));
        case Right(:final value):
          final university = _find(value, universityId);
          if (university == null) {
            return emit(
              const UniversityProgrammesState(
                status: CatalogueStatus.notFound,
              ),
            );
          }
          emit(state.copyWith(university: university));
      }
      await _loadFirst(generation, emit, keepOnFailure: shown);
    } finally {
      event.done?.complete();
    }
  }

  // The header from the cached list, then the first page.
  Future<void> _loadHeaderAndFirst(
    int generation,
    Emitter<UniversityProgrammesState> emit,
  ) async {
    final universityId = _universityId;
    if (universityId == null) return;
    final offline = await _isOffline();
    if (!_isCurrent(generation)) return;
    final list = await _getUniversities(const RefreshParams());
    if (!_isCurrent(generation)) return;
    switch (list) {
      case Left(:final value):
        return emit(
          state.withFailure(offline ? const Failure.network() : value),
        );
      case Right(:final value):
        final university = _find(value, universityId);
        if (university == null) {
          return emit(
            const UniversityProgrammesState(status: CatalogueStatus.notFound),
          );
        }
        emit(state.copyWith(university: university));
        if (offline) return emit(state.withFailure(const Failure.network()));
        await _loadFirst(generation, emit);
    }
  }

  // The first page at the state's level; while the fallback is pending, a
  // level with nothing gives way to every level.
  Future<void> _loadFirst(
    int generation,
    Emitter<UniversityProgrammesState> emit, {
    bool keepOnFailure = false,
  }) async {
    final universityId = _universityId;
    if (universityId == null) return;
    if (!keepOnFailure && await _isOffline()) {
      if (_isCurrent(generation)) {
        emit(state.withFailure(const Failure.network()));
      }
      return;
    }
    var levelId = state.levelId;
    var result = await _first(universityId, levelId);
    if (!_isCurrent(generation)) return;
    if (_fallbackPending && levelId != null) {
      if (result case Right(:final value) when value.total == 0) {
        levelId = null;
        result = await _first(universityId, null);
        if (!_isCurrent(generation)) return;
      }
    }
    switch (result) {
      case Left(:final value) when keepOnFailure:
        emit(state.copyWith(refreshFailure: value));
      case Left(:final value):
        emit(state.withFailure(value));
      case Right(:final value):
        _fallbackPending = false;
        emit(state.withFirstPage(value, levelId));
    }
  }

  Future<Either<Failure, ProgrammePage>> _first(int universityId, int? level) =>
      _getProgrammes(
        UniversityProgrammesParams(universityId: universityId, levelId: level),
      );

  void _loadLevels() => unawaited(
    _getOverview(const RefreshParams()).then((overview) {
      if (isClosed) return;
      if (overview case Right(:final value)) {
        add(UniversityProgrammesEvent.levelsLoaded(value.levels));
      }
    }),
  );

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
}
