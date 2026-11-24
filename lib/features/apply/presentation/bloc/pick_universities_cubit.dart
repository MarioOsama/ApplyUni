import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/toggle_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'pick_universities_state.dart';

/// Pick universities (AP.3 / AP.4; spec 006 US1, research R6, R15).
///
/// It opens on the selection's programme. Universities already found for
/// that programme this session show at once, offline too; otherwise it
/// checks the connection first (the offline state), then searches. Once
/// found, the picked universities take their rows' records (FR-003a).
///
/// The ticks mirror the selection: each tick changes it at once, so the
/// selection bar is right whichever way the student leaves. Unticking the
/// last one clears the selection (US1 #6); the screen keeps its programme,
/// so a new tick starts it again.
class PickUniversitiesCubit extends Cubit<PickUniversitiesState> {
  /// Creates the cubit.
  PickUniversitiesCubit({
    required FindOfferingsUseCase findOfferings,
    required ToggleUniversityUseCase toggleUniversity,
    required WatchSelectionUseCase watchSelection,
    required ClearSelectionUseCase clearSelection,
    required RefreshSelectionUseCase refreshSelection,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _findOfferings = findOfferings,
       _toggleUniversity = toggleUniversity,
       _watchSelection = watchSelection,
       _clearSelection = clearSelection,
       _refreshSelection = refreshSelection,
       _getConnectivity = getConnectivity,
       super(const PickUniversitiesState());

  final FindOfferingsUseCase _findOfferings;
  final ToggleUniversityUseCase _toggleUniversity;
  final WatchSelectionUseCase _watchSelection;
  final ClearSelectionUseCase _clearSelection;
  final RefreshSelectionUseCase _refreshSelection;
  final GetConnectivityStatusUseCase _getConnectivity;

  StreamSubscription<Selection?>? _selection;

  // Each load takes a new number; a reply for an older one is dropped.
  int _generation = 0;

  /// Opens on the current selection's programme. With no selection (the
  /// route lets none through) it shows the failure state.
  Future<void> load() async {
    final selection = state.subject == null ? _watchSelection.current : null;
    if (selection != null) {
      emit(
        state.copyWith(
          subject: selection.subject,
          startUniversityId: selection.startUniversityId,
          picked: _ids(selection),
        ),
      );
      unawaited(_selection?.cancel());
      _selection = _watchSelection(const NoParams()).listen(_onSelection);
    }
    final subject = state.subject;
    final startUniversityId = state.startUniversityId;
    if (subject == null || startUniversityId == null) {
      return emit(
        state.copyWith(
          status: PickUniversitiesStatus.failure,
          failure: const Failure.unknown(),
        ),
      );
    }
    final generation = ++_generation;
    final params = FindOfferingsParams(
      subject: subject,
      startUniversityId: startUniversityId,
    );
    final cached = _findOfferings.cached(params);
    if (cached != null) return _found(cached);

    emit(state.copyWith(status: PickUniversitiesStatus.loading, failure: null));
    if (await _isOffline()) {
      if (_isCurrent(generation)) {
        emit(state.copyWith(status: PickUniversitiesStatus.offline));
      }
      return;
    }
    final result = await _findOfferings(params);
    if (!_isCurrent(generation)) return;
    switch (result) {
      case Right(:final value):
        _found(value);
      case Left(:final value):
        emit(
          state.copyWith(
            status: value is NetworkFailure
                ? PickUniversitiesStatus.offline
                : PickUniversitiesStatus.failure,
            failure: value,
          ),
        );
    }
  }

  /// "Try again" on the error or offline state.
  Future<void> retry() => load();

  /// Ticks or unticks [offering]'s university. Past the limit nothing
  /// changes: those rows are disabled anyway.
  void toggle(Offering offering) {
    final subject = state.subject;
    final startUniversityId = state.startUniversityId;
    if (subject == null || startUniversityId == null) return;
    _toggleUniversity(
      ToggleUniversityParams(
        subject: subject,
        startUniversityId: startUniversityId,
        offering: offering,
      ),
    );
  }

  /// "Show {n} more".
  void showMore() => emit(state.copyWith(showAll: true));

  /// "Done": with nothing ticked the selection is gone (US1 #6).
  void done() {
    if (state.picked.isEmpty) _clearSelection();
  }

  void _found(List<Offering> offerings) {
    _refreshSelection(offerings);
    // A ticked university past the first rows would hide behind "Show
    // more": show them all then.
    final hidden = offerings
        .skip(PickUniversitiesState.firstRows)
        .any((o) => state.picked.contains(o.universityId));
    emit(
      state.copyWith(
        status: PickUniversitiesStatus.success,
        offerings: offerings,
        showAll: state.showAll || hidden,
        failure: null,
      ),
    );
  }

  void _onSelection(Selection? selection) {
    if (isClosed) return;
    emit(state.copyWith(picked: _ids(selection)));
  }

  // Only a selection of this screen's programme ticks rows.
  Set<int> _ids(Selection? selection) {
    final subject = state.subject;
    if (selection == null) return const {};
    if (subject != null && selection.key != ProgrammeKey.of(subject)) {
      return const {};
    }
    return {for (final o in selection.universities) o.universityId};
  }

  bool _isCurrent(int generation) => !isClosed && generation == _generation;

  Future<bool> _isOffline() async {
    final status = await _getConnectivity(const NoParams());
    return status.getOrElse((_) => ConnectivityStatus.online) ==
        ConnectivityStatus.offline;
  }

  @override
  Future<void> close() async {
    await _selection?.cancel();
    return super.close();
  }
}
