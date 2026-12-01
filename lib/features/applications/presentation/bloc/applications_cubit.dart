import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bounded_pool.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/watch_applications_changes_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_effect.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'applications_effect.dart';
export 'applications_state.dart';

/// The Applications tab (MA.1, MA.3 – MA.6; spec 007 US1, research R4).
///
/// [load] shows the list; the cards appear as soon as the list is read, and
/// each card's field and level arrive after, one lookup at a time per
/// distinct `(department, programme)`, merged into the state as they land.
/// [refresh] and a change from [WatchApplicationsChangesUseCase] (a send
/// finished) reload over the cards: they stay, with `refreshing` true.
///
/// Only [load], [refresh] and the changes stream start requests. In
/// particular nothing reacts to the repository being cleared on sign-out or
/// expiry: that reload would go out with no token, answer 401 and expire the
/// session again.
class ApplicationsCubit extends Cubit<ApplicationsState> {
  /// Creates the cubit. Call [load] to read the list.
  ApplicationsCubit({
    required GetApplicationsUseCase getApplications,
    required WatchApplicationsChangesUseCase watchChanges,
    required GetApplicationLabelsUseCase getLabels,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getApplications = getApplications,
       _getLabels = getLabels,
       _getConnectivity = getConnectivity,
       super(const ApplicationsState.loading()) {
    _changes = watchChanges(const NoParams()).listen((_) {
      // Before the first load there is nothing to reload: the load itself
      // reads the list, which a send has already marked stale.
      if (_started) unawaited(_reload());
    });
  }

  /// How many label lookups run at once. Each is one `programs/{id}`
  /// request, running beside whatever else the student taps; the catalogue
  /// itself uses 4 for its own reads, so labels stay under that.
  static const int labelConcurrency = 3;

  final GetApplicationsUseCase _getApplications;
  final GetApplicationLabelsUseCase _getLabels;
  final GetConnectivityStatusUseCase _getConnectivity;
  final BoundedPool _labelPool = BoundedPool(labelConcurrency);
  late final StreamSubscription<void> _changes;

  bool _started = false;

  // Each load, reload and close takes a new number; an answer, or a label,
  // for an older one is dropped. The pool can't cancel queued lookups, so
  // each checks it when it starts.
  int _generation = 0;

  /// Reads the list, through the loading state.
  ///
  /// Always passes through `loading` first and never keeps older cards, so
  /// a cubit that outlived a sign-out can't show the previous student's
  /// list. Try again (MA.5, MA.6) calls it too.
  Future<void> load() => _load(refresh: false);

  // [refresh] false reads the session copy of the list when it is fresh;
  // true always asks the server.
  Future<void> _load({required bool refresh}) async {
    _started = true;
    final generation = ++_generation;
    emit(const ApplicationsState.loading());
    if (await _isOffline()) {
      if (_isCurrent(generation)) emit(const ApplicationsState.offline());
      return;
    }
    final result = await _getApplications(
      GetApplicationsParams(refresh: refresh),
    );
    if (_isCurrent(generation)) _show(result, generation, keepCards: false);
  }

  /// Pull to refresh: asks the server again and keeps the cards on screen
  /// (`refreshing` true) until it answers. The future ends then, without
  /// waiting for the labels.
  ///
  /// A pull that fails leaves the cards and signals once through
  /// `effect`; a 401 doesn't (the session handler is already taking the
  /// student to Sign in). Called while no cards show (empty, error or
  /// offline), it shows what [load] shows but asks the server too: the
  /// session copy may be an empty list that was cached before an application
  /// was sent elsewhere.
  Future<void> refresh() => _reload();

  Future<void> _reload() async {
    _started = true;
    final current = state;
    if (current is! ApplicationsLoaded) return _load(refresh: true);
    final generation = ++_generation;
    // The last message was shown already: a new pull starts clean.
    emit(current.copyWith(refreshing: true, effect: null));
    if (await _isOffline()) {
      if (_isCurrent(generation)) {
        _refreshFailed(const Failure.network());
      }
      return;
    }
    final result = await _getApplications(
      const GetApplicationsParams(refresh: true),
    );
    if (_isCurrent(generation)) _show(result, generation, keepCards: true);
  }

  void _show(
    Either<Failure, List<ApplicationSummary>> result,
    int generation, {
    required bool keepCards,
  }) {
    switch (result) {
      case Right(value: final items) when items.isEmpty:
        emit(const ApplicationsState.empty());
      case Right(value: final items):
        // Labels already known stay, so a pull doesn't blink them off.
        final known = switch (state) {
          ApplicationsLoaded(:final labels) => labels,
          _ => const <int, ApplicationLabels>{},
        };
        final ids = {for (final item in items) item.id};
        final labels = {
          for (final entry in known.entries)
            if (ids.contains(entry.key)) entry.key: entry.value,
        };
        emit(ApplicationsState.loaded(items: items, labels: labels));
        _fetchLabels(generation, items, labels);
      // The session handler signs the student out; no error state.
      case Left(value: UnauthorizedFailure()):
        if (keepCards) _stopRefreshing();
      case Left(value: final failure) when keepCards:
        _refreshFailed(failure);
      // Only a lost connection reads as offline; a timeout is an error
      // with Try again, as on the catalogue screens.
      case Left(value: NetworkFailure()):
        emit(const ApplicationsState.offline());
      case Left(value: final failure):
        emit(ApplicationsState.failure(failure));
    }
  }

  void _stopRefreshing() {
    if (state case final ApplicationsLoaded loaded) {
      emit(loaded.copyWith(refreshing: false));
    }
  }

  void _refreshFailed(Failure failure) {
    if (state case final ApplicationsLoaded loaded) {
      emit(
        loaded.copyWith(
          refreshing: false,
          effect: ApplicationsRefreshFailedEffect(failure),
        ),
      );
    }
  }

  // Looks up the labels of the applications that have none yet, once per
  // distinct (department, first programme): two applications for the same
  // programme share one lookup. Each result merges into the state as it
  // lands.
  void _fetchLabels(
    int generation,
    List<ApplicationSummary> items,
    Map<int, ApplicationLabels> known,
  ) {
    final groups = <(int, int?), List<int>>{};
    for (final item in items) {
      // A lookup that found nothing is retried on the next load: it may
      // have failed for a lost connection.
      if (known[item.id] case final labels? when !labels.isEmpty) continue;
      groups
          .putIfAbsent((item.departmentId, item.firstProgrammeId), () => [])
          .add(item.id);
    }
    for (final MapEntry(key: (departmentId, programmeId), value: ids)
        in groups.entries) {
      unawaited(
        _labelPool
            .run(() async {
              if (!_isCurrent(generation)) return;
              final result = await _getLabels(
                GetApplicationLabelsParams(
                  departmentId: departmentId,
                  programmeId: programmeId,
                ),
              );
              if (!_isCurrent(generation)) return;
              _mergeLabels(
                ids,
                result.getOrElse((_) => ApplicationLabels.none),
              );
            })
            // The use case never fails; this keeps a surprise from
            // becoming an unhandled error. The card just shows no label.
            .onError<Object>((_, _) {}),
      );
    }
  }

  void _mergeLabels(List<int> ids, ApplicationLabels labels) {
    final current = state;
    if (current is! ApplicationsLoaded) return;
    emit(
      current.copyWith(
        labels: {...current.labels, for (final id in ids) id: labels},
      ),
    );
  }

  Future<bool> _isOffline() async {
    final status = await _getConnectivity(const NoParams());
    return status.getOrElse((_) => ConnectivityStatus.online) ==
        ConnectivityStatus.offline;
  }

  bool _isCurrent(int generation) => !isClosed && generation == _generation;

  @override
  Future<void> close() async {
    // Invalidates every pending answer and queued label lookup.
    _generation++;
    await _changes.cancel();
    return super.close();
  }
}
