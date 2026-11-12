import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_fetch.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:fpdart/fpdart.dart';

/// What a load hands back.
typedef SavedLoadResult = Either<Failure, List<SavedProgramme>>;

/// What the request a load runs answers.
typedef SavedFetchResult = Either<Failure, SavedFetch>;

/// Holds the student's Saved list in memory for the session (spec 006,
/// research R4 and R9), and tells listeners about each change.
///
/// It is dumb about the server: the repository hands it the request to run
/// and drives the optimistic writes. What it owns is the state, the one
/// shared load, and the guard against late answers.
///
/// **Race guard.** [clear] (sign-out and expiry) bumps [generation]. A load
/// or write that started under an older generation is dropped when it
/// resolves, so it can never refill or change the list of whoever signs in
/// next. Writes read [generation] before their optimistic step and hand it
/// back with their closing step.
///
/// **Left the catalogue** (FR-034). When a load lands over a loaded list,
/// the programmes the server reports without details (`SavedFetch`) are
/// named from that previous list, and the new `SavedLoaded` carries them
/// once in `leftCatalogue`. With no previous list, or an id it doesn't hold,
/// the item is dropped silently. A programme merely missing from the reply
/// (removed on another phone) is never reported.
class SavedStore implements UserDataScope {
  final StreamController<SavedState> _changes =
      StreamController<SavedState>.broadcast(sync: true);

  SavedState _state = const SavedIdle();
  int _generation = 0;
  int _loadSeq = 0;
  Future<SavedLoadResult>? _inFlight;

  /// The state now.
  SavedState get current => _state;

  /// Every later change of the state.
  Stream<SavedState> get changes => _changes.stream;

  /// How many times the store was cleared. See the class comment.
  int get generation => _generation;

  /// The list: the loaded one now, the one in flight, or a new one made by
  /// [fetch].
  ///
  /// - loaded and not [refresh]: the list in memory, [fetch] not called;
  /// - a load in flight and not [refresh]: that same future;
  /// - otherwise [fetch] runs. The state goes `SavedLoading`, except on a
  ///   [refresh] of a loaded list, which stays on screen meanwhile.
  ///
  /// A failure leaves `SavedFailed`, except when a list is already loaded:
  /// then it stays, and only the result carries the failure. A result that
  /// is no longer current (the store was cleared, or a newer load started)
  /// is returned to its caller but never applied.
  Future<SavedLoadResult> load(
    Future<SavedFetchResult> Function() fetch, {
    bool refresh = false,
  }) {
    final state = _state;
    if (!refresh) {
      if (state is SavedLoaded) return Future.value(Right(state.programmes));
      final running = _inFlight;
      if (running != null) return running;
    }
    if (state is! SavedLoaded) _setState(const SavedLoading());
    final generation = _generation;
    final seq = ++_loadSeq;
    late final Future<SavedLoadResult> future;
    future = _run(fetch, generation, seq).whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    return _inFlight = future;
  }

  Future<SavedLoadResult> _run(
    Future<SavedFetchResult> Function() fetch,
    int generation,
    int seq,
  ) async {
    final fetched = await fetch();
    final result = fetched.map((f) => f.programmes);
    if (generation != _generation || seq != _loadSeq) return result;
    return fetched.match(
      (failure) {
        final state = _state;
        if (state is! SavedLoaded) _setState(SavedFailed(failure));
        return Left(failure);
      },
      (fetch) {
        _setState(_merge(fetch.programmes, fetch.leftCatalogueIds));
        final state = _state;
        return Right(
          state is SavedLoaded ? state.programmes : fetch.programmes,
        );
      },
    );
  }

  // The server's list, with the writes still in flight kept on top of it:
  // an add the server may not list yet stays, a removal it may not have
  // applied yet stays removed. Their rollbacks then still find their place.
  SavedLoaded _merge(List<SavedProgramme> rows, List<int> leftIds) {
    final before = _state;
    final pending = before is SavedLoaded ? before.pending : const <int>{};
    final left = _named(before, leftIds);
    if (pending.isEmpty) {
      return SavedLoaded(List.unmodifiable(rows), const {}, left);
    }
    final local = (before as SavedLoaded).programmes;
    final merged = [
      for (final row in local)
        if (pending.contains(row.programmeId) &&
            !rows.any((r) => r.programmeId == row.programmeId))
          row,
      for (final row in rows)
        if (!pending.contains(row.programmeId) ||
            local.any((l) => l.programmeId == row.programmeId))
          row,
    ];
    return SavedLoaded(
      List.unmodifiable(merged),
      Set.unmodifiable(pending),
      left,
    );
  }

  // The rows of [before] that [leftIds] name, in the server's order. A row
  // with a write in flight is the student's own doing, so it is not one.
  List<SavedProgramme> _named(SavedState before, List<int> leftIds) {
    if (before is! SavedLoaded || leftIds.isEmpty) return const [];
    return List.unmodifiable([
      for (final id in leftIds)
        for (final row in before.programmes)
          if (row.programmeId == id && !before.isPending(id)) row,
    ]);
  }

  /// Puts [row] into the loaded list at [at] (0 is the top; clamped to the
  /// list) and marks its programme pending. False, and nothing changes,
  /// when the list isn't loaded or already holds the programme.
  bool insert(SavedProgramme row, {int at = 0}) {
    final state = _state;
    if (state is! SavedLoaded || state.contains(row.programmeId)) return false;
    final rows = [...state.programmes]
      ..insert(at.clamp(0, state.programmes.length), row);
    _setLoaded(rows, {...state.pending, row.programmeId});
    return true;
  }

  /// The server accepted the add of [programmeId]: the row takes the
  /// server's [entryId] and [savedAt], and the programme is no longer
  /// pending. A late call from before a [clear] is dropped.
  void confirm(
    int programmeId, {
    required int entryId,
    required DateTime savedAt,
    required int generation,
  }) {
    if (generation != _generation) return;
    final state = _state;
    if (state is! SavedLoaded) return;
    _setLoaded(
      [
        for (final row in state.programmes)
          if (row.programmeId == programmeId)
            row.confirmed(entryId: entryId, savedAt: savedAt)
          else
            row,
      ],
      {...state.pending}..remove(programmeId),
    );
  }

  /// The add of [programmeId] failed: its row goes again, and the
  /// programme is no longer pending.
  void rollbackInsert(int programmeId, {required int generation}) {
    if (generation != _generation) return;
    final state = _state;
    if (state is! SavedLoaded) return;
    _setLoaded(
      [
        for (final row in state.programmes)
          if (row.programmeId != programmeId) row,
      ],
      {...state.pending}..remove(programmeId),
    );
  }

  /// Takes programme [programmeId] out of the loaded list and marks it
  /// pending. Returns the row and the index it had, for [restore]; null,
  /// and nothing changes, when the list isn't loaded or lacks it.
  ({SavedProgramme row, int index})? removeOptimistic(int programmeId) {
    final state = _state;
    if (state is! SavedLoaded) return null;
    final index = state.programmes.indexWhere(
      (row) => row.programmeId == programmeId,
    );
    if (index < 0) return null;
    final row = state.programmes[index];
    _setLoaded(
      [...state.programmes]..removeAt(index),
      {...state.pending, programmeId},
    );
    return (row: row, index: index);
  }

  /// The removal of [programmeId] went through: it is no longer pending.
  void completeRemove(int programmeId, {required int generation}) {
    if (generation != _generation) return;
    final state = _state;
    if (state is! SavedLoaded) return;
    _setLoaded(state.programmes, {...state.pending}..remove(programmeId));
  }

  /// The removal failed: [row] returns at [index] (clamped), and its
  /// programme is no longer pending.
  void restore(SavedProgramme row, int index, {required int generation}) {
    if (generation != _generation) return;
    final state = _state;
    if (state is! SavedLoaded) return;
    final rows = [...state.programmes];
    if (!state.contains(row.programmeId)) {
      rows.insert(index.clamp(0, rows.length), row);
    }
    _setLoaded(rows, {...state.pending}..remove(row.programmeId));
  }

  @override
  Future<void> onSignedOut() async => clear();

  @override
  Future<void> onSessionExpired() async => clear();

  /// Drops the list and everything in flight: back to `SavedIdle`.
  void clear() {
    _generation++;
    _inFlight = null;
    _setState(const SavedIdle());
  }

  void _setLoaded(List<SavedProgramme> rows, Set<int> pending) => _setState(
    SavedLoaded(List.unmodifiable(rows), Set.unmodifiable(pending)),
  );

  void _setState(SavedState next) {
    if (next == _state) return;
    _state = next;
    _changes.add(next);
  }
}
