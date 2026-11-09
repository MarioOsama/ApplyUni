import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/event_transformers.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/university_search.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_universities_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_event.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'catalogue_status.dart';
export 'universities_event.dart';
export 'universities_state.dart';

/// The Universities list and its search (U.4–U.6, U.8, U.9, U.11; spec 005
/// US1, US2).
///
/// It starts in [CatalogueStatus.loading], so the placeholders show on the
/// first frame. An empty catalogue is [CatalogueStatus.empty] (U.11).
/// Offline or a lost connection shows the offline state, any other failure
/// the error state (research R18). The search filters on the phone, with
/// the text never logged (research R11, FR-040).
class UniversitiesBloc extends Bloc<UniversitiesEvent, UniversitiesState> {
  /// Creates the bloc.
  UniversitiesBloc({
    required GetUniversitiesUseCase getUniversities,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getUniversities = getUniversities,
       _getConnectivity = getConnectivity,
       super(const UniversitiesState()) {
    // A repeat of either while it runs adds nothing: a second load is
    // dropped, and a second pull waits for the first, then reloads.
    on<UniversitiesStarted>(_onStarted, transformer: droppable());
    on<UniversitiesRefreshed>(_onRefreshed, transformer: sequential());
    on<UniversitiesQueryChanged>(
      _onQueryChanged,
      transformer: debounce(searchDebounce),
    );
    on<UniversitiesCleared>(_onCleared);
  }

  /// How long the search waits after the last keystroke (research R11).
  static const Duration searchDebounce = Duration(milliseconds: 250);

  final GetUniversitiesUseCase _getUniversities;
  final GetConnectivityStatusUseCase _getConnectivity;

  // Shared by both handlers, which bloc runs side by side: a pull that
  // arrives during a load is ignored, and the other way round.
  bool _busy = false;

  Future<void> _onStarted(
    UniversitiesStarted event,
    Emitter<UniversitiesState> emit,
  ) async {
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
      emit(_settled(await _fetch(refresh: false)));
    } finally {
      _busy = false;
    }
  }

  Future<void> _onRefreshed(
    UniversitiesRefreshed event,
    Emitter<UniversitiesState> emit,
  ) async {
    if (_busy) {
      event.done?.complete();
      return;
    }
    _busy = true;
    try {
      final result = await _fetch(refresh: true);
      // A list on screen stays when the pull fails (spec Edge Cases).
      if (state.status == CatalogueStatus.success) {
        emit(switch (result) {
          Right(:final value) when value.isNotEmpty => _withList(value),
          Right() => _settled(result),
          Left(:final value) => state.copyWith(refreshFailure: value),
        });
      } else {
        emit(_settled(result));
      }
    } finally {
      _busy = false;
      event.done?.complete();
    }
  }

  // The newest search event as added, before the debounce: a text still
  // waiting when "Clear search" comes must not land after it.
  UniversitiesEvent? _latestSearch;

  @override
  void onEvent(UniversitiesEvent event) {
    super.onEvent(event);
    if (event is UniversitiesQueryChanged || event is UniversitiesCleared) {
      _latestSearch = event;
    }
  }

  // Only the query changes: the status, and a failed or loading list,
  // stay; a list that arrives later is filtered with it (_withList).
  void _onQueryChanged(
    UniversitiesQueryChanged event,
    Emitter<UniversitiesState> emit,
  ) {
    if (!identical(event, _latestSearch)) return;
    emit(_withQuery(event.text));
  }

  void _onCleared(UniversitiesCleared event, Emitter<UniversitiesState> emit) =>
      emit(_withQuery(''));

  UniversitiesState _withQuery(String query) {
    final split = UniversitySearch.split(state.all, query);
    return state.copyWith(
      query: query,
      matches: split.matches,
      others: split.others,
    );
  }

  // Offline is reported as a NetworkFailure without a request. A status
  // the platform can't read isn't "offline": the request decides.
  Future<Either<Failure, List<University>>> _fetch({
    required bool refresh,
  }) async {
    final connectivity = await _getConnectivity(const NoParams());
    if (connectivity case Right(value: ConnectivityStatus.offline)) {
      return const Left(Failure.network());
    }
    return _getUniversities(RefreshParams(refresh: refresh));
  }

  UniversitiesState _settled(Either<Failure, List<University>> result) =>
      switch (result) {
        Right(:final value) when value.isEmpty => state.copyWith(
          status: CatalogueStatus.empty,
          all: const [],
          matches: const [],
          others: const [],
          failure: null,
          refreshFailure: null,
        ),
        Right(:final value) => _withList(value),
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

  // A new list keeps the search: the current query is applied to it.
  UniversitiesState _withList(List<University> universities) {
    final split = UniversitySearch.split(universities, state.query);
    return state.copyWith(
      status: CatalogueStatus.success,
      all: universities,
      matches: split.matches,
      others: split.others,
      failure: null,
      refreshFailure: null,
    );
  }
}
