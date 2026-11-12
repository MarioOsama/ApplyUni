import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/remove_saved_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/watch_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_effect.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'saved_effect.dart';
export 'saved_list_state.dart';

/// The Saved tab (F.1 – F.6; spec 006 US7, research R9, R15).
///
/// It mirrors the shared Saved list ([WatchSavedUseCase]) as the page's
/// status, and runs the page's actions: pull to refresh, remove with Undo,
/// and Try again. Messages leave as one-shot effects in the state.
///
/// Removing is optimistic: the repository takes the row out of the shared
/// list at once, which this cubit sees on the stream and answers with the
/// "Removed from Saved" effect while the request is still out. A failed
/// request puts the row back, and the effect becomes F.8's text with Retry.
/// Undo waits for a removal still in flight, so its add can never overtake
/// the remove on the server.
///
/// It also holds F.2's pick mode (spec 006 US8): which programmes are
/// ticked, in tick order, and whether the hand-off to the comparison is
/// running. The hand-off itself is the page's callback, so this feature
/// never meets the compare feature. A list that changes under pick mode (a
/// refresh, the sign-out wipe) drops the ticks that left it, and ends pick
/// mode when fewer than two programmes remain.
class SavedCubit extends Cubit<SavedListState> {
  /// Creates the cubit. Call [start] to load the list.
  SavedCubit({
    required WatchSavedUseCase watchSaved,
    required LoadSavedUseCase loadSaved,
    required SaveProgrammeUseCase saveProgramme,
    required RemoveSavedProgrammeUseCase removeSavedProgramme,
  }) : _watchSaved = watchSaved,
       _loadSaved = loadSaved,
       _saveProgramme = saveProgramme,
       _removeSaved = removeSavedProgramme,
       super(_stateOf(watchSaved.current, const SavedListState())) {
    _subscription = watchSaved(const NoParams()).listen(_onSaved);
  }

  /// The most programmes the comparison holds, and so the most that can be
  /// ticked (spec 006 FR-026). Compare's own limit, kept here because the
  /// features do not import each other.
  static const int maxPicks = 3;

  /// The fewest programmes worth comparing.
  static const int minPicks = 2;

  final WatchSavedUseCase _watchSaved;
  final LoadSavedUseCase _loadSaved;
  final SaveProgrammeUseCase _saveProgramme;
  final RemoveSavedProgrammeUseCase _removeSaved;
  late final StreamSubscription<SavedState> _subscription;

  // The writes this cubit has in flight, by programme id: one per
  // programme, so a second tap or a second Undo does nothing.
  final Map<int, _Write> _writes = {};

  /// Loads the list: from memory when the hearts already did, else from
  /// the server. The state follows the shared list.
  Future<void> start() => _load();

  /// Try again after an error or offline (F.5, F.6).
  Future<void> retry() => _load();

  /// Pull to refresh: asks the server again; the future ends when it has
  /// answered, so the indicator shows until then.
  ///
  /// A pull that fails over a loaded list leaves the list and shows the
  /// failure as an effect. A 401 does not: the session handler is already
  /// taking the student to Sign in.
  Future<void> refresh() async {
    final result = await _loadSaved(const LoadSavedParams(refresh: true));
    if (isClosed) return;
    _sync();
    if (result case Left(value: final failure)
        when failure is! UnauthorizedFailure &&
            _watchSaved.current is SavedLoaded) {
      emit(state.copyWith(effect: SavedRefreshFailedEffect(failure)));
    }
  }

  /// Removes programme [programmeId] from the list (the row's heart).
  ///
  /// The row goes at once. Offline, the row stays and the offline effect
  /// shows (FR-023); any other failure puts the row back and shows F.8's
  /// text with Retry. Ignored for a programme that is not in the list, or
  /// has a write in flight.
  Future<void> remove(int programmeId) async {
    final saved = _watchSaved.current;
    if (saved is! SavedLoaded ||
        saved.isPending(programmeId) ||
        _writes.containsKey(programmeId)) {
      return;
    }
    final index = saved.programmes.indexWhere(
      (row) => row.programmeId == programmeId,
    );
    if (index < 0) return;
    final write = _Write.remove(saved.programmes[index], index);
    _writes[programmeId] = write;
    try {
      final result = await _removeSaved(programmeId);
      if (isClosed) return;
      switch (result) {
        case Right():
          // The effect went out when the row left the list; this covers a
          // list that changed without the stream telling us.
          if (!write.changed) {
            emit(
              state.copyWith(effect: SavedRemovedEffect(write.row, index)),
            );
          }
        case Left(value: final failure):
          emit(
            state.copyWith(
              effect: failure is NetworkFailure && !write.changed
                  ? SavedOfflineEffect()
                  : SavedRemoveFailedEffect(programmeId),
            ),
          );
      }
    } finally {
      _writes.remove(programmeId);
      write.done.complete();
    }
  }

  /// Undo of a removal: saves [row] again at [index], its old place.
  ///
  /// It waits for the removal's request first. If that failed, the row is
  /// already back and there is nothing to undo. Offline shows the offline
  /// effect; a programme that left the catalogue shows that notice; any
  /// other failure shows F.8's text with Retry.
  Future<void> undo(SavedProgramme row, int index) async {
    final id = row.programmeId;
    final removing = _writes[id];
    if (removing != null && removing.isRemove) {
      await removing.done.future;
      if (isClosed) return;
    }
    final saved = _watchSaved.current;
    if (saved is! SavedLoaded ||
        saved.contains(id) ||
        saved.isPending(id) ||
        _writes.containsKey(id)) {
      return;
    }
    final write = _Write.save(row, index);
    _writes[id] = write;
    try {
      final result = await _saveProgramme(SaveProgrammeParams(row, at: index));
      if (isClosed) return;
      switch (result) {
        case Right(value: SaveOutcome.programmeGone):
          emit(state.copyWith(effect: SavedProgrammeGoneEffect(row.name)));
        case Right():
          break;
        case Left(value: final failure):
          emit(
            state.copyWith(
              effect: failure is NetworkFailure && !write.changed
                  ? SavedOfflineEffect()
                  : SavedSaveFailedEffect(row, index),
            ),
          );
      }
    } finally {
      _writes.remove(id);
      write.done.complete();
    }
  }

  /// F.1's Compare button: starts picking, with nothing ticked.
  ///
  /// Ignored unless the list is showing at least [minPicks] programmes.
  void startPicking() {
    if (state.picking ||
        state.status != SavedListStatus.loaded ||
        state.programmes.length < minPicks) {
      return;
    }
    emit(state.copyWith(picking: true, picked: const []));
  }

  /// Cancel, or system back: leaves pick mode, forgetting the ticks.
  ///
  /// Ignored while the hand-off runs.
  void cancelPicking() {
    if (!state.picking || state.comparing) return;
    emit(state.copyWith(picking: false, picked: const []));
  }

  /// Ticks programme [programmeId], or unticks it when it is ticked.
  ///
  /// A fourth tick is refused ([maxPicks]); so is one for a programme that
  /// is not in the list, and any change while the hand-off runs.
  void togglePick(int programmeId) {
    if (!state.picking || state.comparing) return;
    if (state.picked.contains(programmeId)) {
      emit(
        state.copyWith(
          picked: [
            for (final id in state.picked)
              if (id != programmeId) id,
          ],
        ),
      );
      return;
    }
    final inList = state.programmes.any((p) => p.programmeId == programmeId);
    if (!inList || state.picked.length >= maxPicks) return;
    emit(state.copyWith(picked: [...state.picked, programmeId]));
  }

  /// "Compare {n} programmes": hands the ticked programmes, in tick order,
  /// to [handOff], and leaves pick mode when it answers true. On false the
  /// ticks stay, so the student can try again.
  ///
  /// Ignored with fewer than [minPicks] ticked, and while a hand-off is
  /// already running, so a double tap hands over once.
  Future<void> compare(
    Future<bool> Function(List<SavedProgramme> picked) handOff,
  ) async {
    if (!state.picking ||
        state.comparing ||
        state.picked.length < minPicks ||
        state.picked.length > maxPicks) {
      return;
    }
    final byId = {for (final p in state.programmes) p.programmeId: p};
    final picked = [
      for (final id in state.picked) ?byId[id],
    ];
    emit(state.copyWith(comparing: true));
    var handedOver = false;
    try {
      handedOver = await handOff(picked);
    } finally {
      if (!isClosed) {
        emit(
          handedOver
              ? state.copyWith(
                  comparing: false,
                  picking: false,
                  picked: const [],
                )
              : state.copyWith(comparing: false),
        );
      }
    }
  }

  Future<void> _load() async {
    await _loadSaved(const LoadSavedParams());
    if (!isClosed) _sync();
  }

  // The shared list may have changed without the stream reaching us (a
  // load answered from memory), so a closing step re-reads it.
  void _sync() => emit(_stateOf(_watchSaved.current, state));

  void _onSaved(SavedState saved) {
    if (isClosed) return;
    SavedEffect? effect;
    if (saved is SavedLoaded) {
      for (final MapEntry(key: id, value: write) in _writes.entries) {
        if (write.changed || saved.contains(id) == write.wasPresent) continue;
        write.changed = true;
        if (write.isRemove) effect = SavedRemovedEffect(write.row, write.index);
      }
    }
    final next = _stateOf(saved, state);
    emit(effect == null ? next : next.copyWith(effect: effect));
    // A load that lost rows to the catalogue says so once (FR-034), after
    // the state that shows the list without them.
    if (saved is SavedLoaded && saved.leftCatalogue.isNotEmpty) {
      emit(
        state.copyWith(
          effect: SavedLeftCatalogueEffect([
            for (final row in saved.leftCatalogue) row.name,
          ]),
        ),
      );
    }
  }

  // [saved] as the page shows it, keeping [base]'s effect and its pick mode,
  // less what the list no longer holds.
  static SavedListState _stateOf(SavedState saved, SavedListState base) =>
      _picksOf(_listOf(saved, base));

  // Pick mode follows the list: ticks for programmes that left are dropped,
  // and fewer than two programmes end it.
  static SavedListState _picksOf(SavedListState next) {
    if (!next.picking) return next;
    if (next.status != SavedListStatus.loaded ||
        next.programmes.length < minPicks) {
      return next.copyWith(picking: false, picked: const []);
    }
    final ids = {for (final p in next.programmes) p.programmeId};
    final kept = [
      for (final id in next.picked)
        if (ids.contains(id)) id,
    ];
    return kept.length == next.picked.length
        ? next
        : next.copyWith(picked: kept);
  }

  static SavedListState _listOf(SavedState saved, SavedListState base) =>
      switch (saved) {
        SavedIdle() || SavedLoading() => base.copyWith(
          status: SavedListStatus.loading,
          programmes: const [],
          pending: const {},
        ),
        SavedLoaded(:final programmes, :final pending) => base.copyWith(
          status: programmes.isEmpty
              ? SavedListStatus.empty
              : SavedListStatus.loaded,
          programmes: programmes,
          pending: pending,
        ),
        // Only a lost connection reads as offline; a timeout is an error
        // with Try again, as on the catalogue screens.
        SavedFailed(:final failure) => base.copyWith(
          status: failure is NetworkFailure
              ? SavedListStatus.offline
              : SavedListStatus.error,
          programmes: const [],
          pending: const {},
        ),
      };

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

// A removal or an Undo in flight. [changed] turns true when the shared
// list first shows the row leaving (or, for an Undo, arriving): that is how
// a failure that left the row alone (offline, checked before anything
// moved) is told from one that rolled it back.
class _Write {
  _Write.remove(this.row, this.index) : isRemove = true, wasPresent = true;

  _Write.save(this.row, this.index) : isRemove = false, wasPresent = false;

  final SavedProgramme row;
  final int index;
  final bool isRemove;
  final bool wasPresent;
  bool changed = false;
  final Completer<void> done = Completer<void>();
}
