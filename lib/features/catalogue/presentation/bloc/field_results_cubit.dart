import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/field_grouping.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_field_results_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'catalogue_status.dart';
export 'field_results_state.dart';

/// A field's programmes grouped by university, at a level (U.2, U.3;
/// spec 005 US3, research R6).
///
/// The field's name and the visible levels come from Explore's overview,
/// which the session cache already holds, so the header shows at once;
/// the results can take seconds for a big field. A level chosen while
/// results load replaces them: an older reply that lands later is dropped.
/// Offline or a lost connection shows the offline state, any other failure
/// the error state (research R18).
class FieldResultsCubit extends Cubit<FieldResultsState> {
  /// Creates the cubit.
  FieldResultsCubit({
    required GetExploreOverviewUseCase getOverview,
    required GetFieldResultsUseCase getFieldResults,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getOverview = getOverview,
       _getFieldResults = getFieldResults,
       _getConnectivity = getConnectivity,
       super(const FieldResultsState());

  final GetExploreOverviewUseCase _getOverview;
  final GetFieldResultsUseCase _getFieldResults;
  final GetConnectivityStatusUseCase _getConnectivity;

  int _fieldId = 0;

  // Each load or level change takes a new number; a reply for an older one
  // is dropped, so the last level chosen is the one shown.
  int _generation = 0;

  /// Loads field [fieldId] (any of its department ids) at [levelId], the
  /// level U.2 was opened with. An unknown or hidden level reads as every
  /// level; an unknown field ends in [CatalogueStatus.notFound].
  Future<void> load(int fieldId, int? levelId) async {
    _fieldId = fieldId;
    final generation = ++_generation;
    // The level is known before anything loads, so leaving now still
    // hands Explore the level it sent.
    emit(
      FieldResultsState(
        field: state.field,
        levels: state.levels,
        levelId: levelId,
      ),
    );
    // The overview comes first even offline: Explore has cached it, so
    // U.13 keeps the field's name and level chips over the offline state.
    // The results fetch then reports offline without a request.
    final overview = await _getOverview(const RefreshParams());
    if (!_isCurrent(generation)) return;
    switch (overview) {
      case Left(:final value):
        return emit(_failed(value));
      case Right(:final value):
        final field = FieldGrouping.byAnyDepartmentId(value.fields, fieldId);
        if (field == null) {
          return emit(state.copyWith(status: CatalogueStatus.notFound));
        }
        emit(
          state.copyWith(
            field: field,
            levels: value.levels,
            levelId: _visible(value.levels, levelId),
          ),
        );
        await _loadResults(generation, field);
    }
  }

  /// Chooses the level [levelId], or every level for null, and loads the
  /// field at it. The cards open as "+ {n} more" again, unless it is the
  /// level already shown.
  Future<void> selectLevel(int? levelId) async {
    final field = state.field;
    final level = _visible(state.levels, levelId);
    if (field == null || level == state.levelId) return;
    final generation = ++_generation;
    emit(
      state.copyWith(
        status: CatalogueStatus.loading,
        levelId: level,
        results: null,
        expanded: const {},
        failure: null,
        refreshFailure: null,
      ),
    );
    await _loadResults(generation, field);
  }

  /// Shows every programme of university [universityId]'s card.
  void expand(int universityId) {
    if (state.expanded.contains(universityId)) return;
    emit(state.copyWith(expanded: {...state.expanded, universityId}));
  }

  /// "Try again" on the error or offline state.
  Future<void> retry() async {
    final field = state.field;
    if (field == null) return load(_fieldId, state.levelId);
    final generation = ++_generation;
    emit(
      state.copyWith(
        status: CatalogueStatus.loading,
        failure: null,
        refreshFailure: null,
      ),
    );
    await _loadResults(generation, field);
  }

  /// Pull to refresh: reloads the results from the server (US1 #7).
  ///
  /// Results on screen stay while it runs, and stay if it fails, with
  /// [FieldResultsState.refreshFailure] set; the open cards stay open. From
  /// the offline or error state it reloads in place, without the
  /// placeholders. The returned future ends when the reload does.
  Future<void> refresh() async {
    final field = state.field;
    if (field == null) return load(_fieldId, state.levelId);
    final generation = ++_generation;
    final shown = state.results != null;
    final result = await _fetch(field, refresh: true);
    if (!_isCurrent(generation)) return;
    if (shown) {
      emit(switch (result) {
        Right(value: final FieldResults results) => _loaded(results),
        Right() => state.copyWith(status: CatalogueStatus.notFound),
        Left(:final value) => state.copyWith(refreshFailure: value),
      });
      return;
    }
    emit(_settled(result));
  }

  Future<void> _loadResults(int generation, Field field) async {
    final result = await _fetch(field, refresh: false);
    if (_isCurrent(generation)) emit(_settled(result));
  }

  // Offline is reported as a NetworkFailure without a request. A status
  // the platform can't read isn't "offline": the request decides.
  Future<Either<Failure, FieldResults?>> _fetch(
    Field field, {
    required bool refresh,
  }) async {
    // Read before the first await: a level chosen meanwhile has its own
    // load.
    final levelId = state.levelId;
    if (await _isOffline()) return const Left(Failure.network());
    return _getFieldResults(
      FieldResultsParams(fieldId: field.id, levelId: levelId, refresh: refresh),
    );
  }

  Future<bool> _isOffline() async {
    final connectivity = await _getConnectivity(const NoParams());
    if (connectivity case Right(value: ConnectivityStatus.offline)) {
      return true;
    }
    return false;
  }

  bool _isCurrent(int generation) => !isClosed && generation == _generation;

  FieldResultsState _settled(Either<Failure, FieldResults?> result) =>
      switch (result) {
        Right(value: final FieldResults results) => _loaded(results),
        Right() => state.copyWith(status: CatalogueStatus.notFound),
        Left(:final value) => _failed(value),
      };

  FieldResultsState _loaded(FieldResults results) => state.copyWith(
    status: results.groups.isEmpty
        ? CatalogueStatus.empty
        : CatalogueStatus.success,
    results: results,
    failure: null,
    refreshFailure: null,
  );

  FieldResultsState _failed(Failure failure) => switch (failure) {
    NetworkFailure() => state.copyWith(
      status: CatalogueStatus.offline,
      failure: const Failure.network(),
      refreshFailure: null,
    ),
    _ => state.copyWith(
      status: CatalogueStatus.failure,
      failure: failure,
      refreshFailure: null,
    ),
  };

  static int? _visible(List<Level> levels, int? levelId) =>
      levels.any((level) => level.id == levelId) ? levelId : null;
}
