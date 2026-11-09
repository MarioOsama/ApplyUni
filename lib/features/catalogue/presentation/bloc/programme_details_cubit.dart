import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'catalogue_status.dart';
export 'programme_details_state.dart';

/// A programme's details (P.1 / P.10; spec 005 US5, research R10).
///
/// The programme comes through `GetProgrammeUseCase`, cached for the
/// session, so coming back from P.2 or P.6 shows it at once and a cached
/// programme still shows offline. Its university comes from the cached
/// list; one that isn't listed leaves [ProgrammeDetailsState.university]
/// null. The levels and fields that name the tags come from the overview,
/// loaded beside the rest: they never hold the screen up.
///
/// "Read more" lives in the page (as on U.7), not here.
class ProgrammeDetailsCubit extends Cubit<ProgrammeDetailsState> {
  /// Creates the cubit.
  ProgrammeDetailsCubit({
    required GetProgrammeUseCase getProgramme,
    required GetExploreOverviewUseCase getOverview,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getProgramme = getProgramme,
       _getOverview = getOverview,
       _getConnectivity = getConnectivity,
       super(const ProgrammeDetailsState());

  final GetProgrammeUseCase _getProgramme;
  final GetExploreOverviewUseCase _getOverview;
  final GetConnectivityStatusUseCase _getConnectivity;

  int? _programmeId;

  // Each load takes a new number; a reply for an older one is dropped.
  int _generation = 0;

  /// Opens programme [programmeId] (null: an id that isn't a number,
  /// which shows not found).
  Future<void> load(int? programmeId) async {
    _programmeId = programmeId;
    final generation = ++_generation;
    if (programmeId == null) {
      return emit(
        const ProgrammeDetailsState(status: CatalogueStatus.notFound),
      );
    }
    emit(ProgrammeDetailsState(levels: state.levels, fields: state.fields));
    if (state.levels.isEmpty || state.fields.isEmpty) {
      unawaited(_loadOverview());
    }
    final offline = await _isOffline();
    if (!_isCurrent(generation)) return;
    final lookup = await _getProgramme(
      ProgrammeParams(programmeId: programmeId),
    );
    if (!_isCurrent(generation)) return;
    emit(switch (lookup) {
      Left(:final value) => _failed(
        offline ? const Failure.network() : value,
      ),
      Right(value: ProgrammeNotFound()) => state.copyWith(
        status: CatalogueStatus.notFound,
      ),
      Right(value: ProgrammeFound(:final programme, :final university)) =>
        state.copyWith(
          status: CatalogueStatus.success,
          programme: programme,
          university: university,
          failure: null,
        ),
    });
  }

  /// "Try again" on the error or offline state.
  Future<void> retry() => load(_programmeId);

  /// Pull to refresh: reloads the programme and its university from the
  /// server. What is on screen stays while it runs, and stays if it fails,
  /// with [ProgrammeDetailsState.refreshFailure] set. The returned future
  /// ends when the reload does.
  Future<void> refresh() async {
    final programmeId = _programmeId;
    if (state.programme == null || programmeId == null) {
      return load(programmeId);
    }
    final generation = ++_generation;
    if (state.levels.isEmpty || state.fields.isEmpty) {
      unawaited(_loadOverview());
    }
    final lookup = await _getProgramme(
      ProgrammeParams(programmeId: programmeId, refresh: true),
    );
    if (!_isCurrent(generation)) return;
    emit(switch (lookup) {
      Left(:final value) => state.copyWith(refreshFailure: value),
      Right(value: ProgrammeNotFound()) => state.copyWith(
        status: CatalogueStatus.notFound,
        refreshFailure: null,
      ),
      Right(value: ProgrammeFound(:final programme, :final university)) =>
        state.copyWith(
          programme: programme,
          university: university,
          refreshFailure: null,
        ),
    });
  }

  Future<void> _loadOverview() async {
    final overview = await _getOverview(const RefreshParams());
    if (isClosed) return;
    if (overview case Right(:final value)) {
      emit(state.copyWith(levels: value.levels, fields: value.fields));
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

  ProgrammeDetailsState _failed(Failure failure) => state.copyWith(
    status: failure is NetworkFailure
        ? CatalogueStatus.offline
        : CatalogueStatus.failure,
    failure: failure is NetworkFailure ? const Failure.network() : failure,
  );
}
