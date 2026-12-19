import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'catalogue_status.dart';
export 'explore_state.dart';

/// Explore's content: the universities, levels, fields and programme
/// counts, loaded as one (spec 005 U.1, research R4).
///
/// It starts in [CatalogueStatus.loading], so the placeholders show on the
/// first frame. Offline or a lost connection shows the offline state, any
/// other failure the error state (research R18).
class ExploreCubit extends Cubit<ExploreState> {
  /// Creates the cubit.
  ExploreCubit({
    required GetExploreOverviewUseCase getOverview,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getOverview = getOverview,
       _getConnectivity = getConnectivity,
       super(const ExploreState());

  final GetExploreOverviewUseCase _getOverview;
  final GetConnectivityStatusUseCase _getConnectivity;

  // Set before the first await, so a load or pull in the same frame sees
  // it. The status can't serve: the first load starts in `loading` too.
  bool _busy = false;

  // The level to start on, kept until the first overview arrives, so
  // "Try again" after a failed first load still starts on it.
  int? _startLevelId;

  /// Loads Explore, from the session cache when it has it. "Try again"
  /// calls it too. Ignored while a load or a pull runs.
  ///
  /// [levelId] is the level to start on: All fields (U.17) opens on the
  /// level Explore had (FR-041). It is chosen once the overview is in, by
  /// [selectLevel]'s rule, so an unknown or hidden id reads as every level.
  Future<void> load({int? levelId}) async {
    if (levelId != null) _startLevelId = levelId;
    if (_busy) return;
    _busy = true;
    try {
      if (state.status != CatalogueStatus.loading) {
        emit(
          state.copyWith(
            status: CatalogueStatus.loading,
            failure: null,
            refreshFailure: null,
          ),
        );
      }
      final result = await _fetch(refresh: false);
      if (isClosed) return;
      emit(_settled(result));
    } finally {
      _busy = false;
    }
  }

  /// Pull to refresh: reloads from the server (US1 #7).
  ///
  /// Loaded content stays on screen while it runs, and stays if it fails,
  /// with [ExploreState.refreshFailure] set. From the offline or error
  /// state it reloads in place, without the placeholders. The returned
  /// future ends when the reload does, so the indicator shows until then.
  Future<void> refresh() async {
    if (_busy) return;
    _busy = true;
    try {
      final result = await _fetch(refresh: true);
      if (isClosed) return;
      final overview = state.overview;
      if (overview != null && state.status == CatalogueStatus.success) {
        emit(switch (result) {
          // A level the new catalogue no longer shows is dropped.
          Right(:final value) => state.copyWith(
            overview: value,
            levelId: _visible(value, state.levelId),
            refreshFailure: null,
          ),
          Left(:final value) => state.copyWith(refreshFailure: value),
        });
        return;
      }
      emit(_settled(result));
    } finally {
      _busy = false;
    }
  }

  /// Chooses the level [levelId], or every level for null (U.1's chips,
  /// FR-010). Only the level changes: the programme count follows it from
  /// the overview, without a request (FR-012). An id that isn't a visible
  /// level reads as every level.
  void selectLevel(int? levelId) {
    final visible = _visible(state.overview, levelId);
    if (visible != state.levelId) emit(state.copyWith(levelId: visible));
  }

  /// Applies the level the field results (U.2) or All fields (U.17)
  /// closed with, so this screen shows what the student last chose there
  /// (FR-014). The same rule as
  /// [selectLevel]: an unknown or hidden id reads as every level.
  void applyReturnedLevel(int? levelId) => selectLevel(levelId);

  int? _takeStartLevel() {
    final levelId = _startLevelId;
    _startLevelId = null;
    return levelId;
  }

  static int? _visible(ExploreOverview? overview, int? levelId) =>
      overview != null && overview.levels.any((level) => level.id == levelId)
      ? levelId
      : null;

  // Offline is reported as a NetworkFailure without a request. A status
  // the platform can't read isn't "offline": the request decides.
  Future<Either<Failure, ExploreOverview>> _fetch({
    required bool refresh,
  }) async {
    final connectivity = await _getConnectivity(const NoParams());
    if (connectivity case Right(value: ConnectivityStatus.offline)) {
      return const Left(Failure.network());
    }
    return _getOverview(RefreshParams(refresh: refresh));
  }

  ExploreState _settled(Either<Failure, ExploreOverview> result) =>
      switch (result) {
        Right(:final value) => state.copyWith(
          status: CatalogueStatus.success,
          overview: value,
          levelId: _visible(value, _takeStartLevel() ?? state.levelId),
          failure: null,
          refreshFailure: null,
        ),
        Left(value: NetworkFailure()) => state.copyWith(
          status: CatalogueStatus.offline,
          failure: const Failure.network(),
          refreshFailure: null,
        ),
        Left(:final value) => state.copyWith(
          status: CatalogueStatus.failure,
          failure: value,
          refreshFailure: null,
        ),
      };
}
