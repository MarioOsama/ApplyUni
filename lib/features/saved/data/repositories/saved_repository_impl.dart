import 'dart:async';

import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/saved/data/datasources/saved_remote_data_source.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_item_model.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_fetch.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/repositories/saved_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The [SavedRepository] over the `Wishlist` endpoints and the in-memory
/// [SavedStore] (spec 006, research R9; contracts/apply-saved-api.md §1).
///
/// Writes are optimistic: the store changes first, the server is asked, and
/// the store is rolled back when the server fails. The data source has
/// already read the two named 400s ("Program not found." on add, "Program is
/// not in the wishlist." on remove).
///
/// Nothing here throws, and only exception types are logged.
class SavedRepositoryImpl implements SavedRepository {
  /// Creates the repository.
  const SavedRepositoryImpl({
    required SavedRemoteDataSource remote,
    required SavedStore store,
    required AppLogger logger,
  }) : _remote = remote,
       _store = store,
       _logger = logger;

  final SavedRemoteDataSource _remote;
  final SavedStore _store;
  final AppLogger _logger;

  @override
  SavedState get current => _store.current;

  @override
  Stream<SavedState> watch() => _store.changes;

  @override
  Future<Either<Failure, List<SavedProgramme>>> load({bool refresh = false}) =>
      _store.load(_fetch, refresh: refresh);

  // An item whose programme is gone is dropped (data-model §3.1) and
  // reported by id, so the store can name it from the previous list
  // (FR-034). PROVISIONAL: it rests on the never-captured `program: null`.
  Future<Either<Failure, SavedFetch>> _fetch() async {
    try {
      final items = await _remote.list();
      return Right(
        SavedFetch(
          WishlistItemModel.toEntities(items),
          leftCatalogueIds: WishlistItemModel.leftCatalogueIds(items),
        ),
      );
    } on Object catch (e) {
      _logger.warning('Saved list failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, SaveOutcome>> save(
    SavedProgramme programme, {
    int at = 0,
  }) async {
    final id = programme.programmeId;
    final state = _store.current;
    if (state is SavedLoaded && state.contains(id)) {
      return const Right(SaveOutcome.saved);
    }
    // Read before the optimistic step: a sign-out while the call is out
    // makes every closing step below a no-op.
    final generation = _store.generation;
    // False when the list isn't loaded: the call still goes, the list is
    // left alone (the hearts stay disabled until it loads).
    final inserted = _store.insert(programme, at: at);
    void rollBack() {
      if (inserted) _store.rollbackInsert(id, generation: generation);
    }

    try {
      final entry = await _remote.add(id);
      if (entry == null) {
        rollBack();
        return const Right(SaveOutcome.programmeGone);
      }
      if (inserted) {
        _store.confirm(
          id,
          entryId: entry.id,
          savedAt: entry.savedAt,
          generation: generation,
        );
        // The catalogue's programme has no university logo, so the row would
        // show without one until the next refresh. Fetch the server's
        // summary quietly; a failure keeps the list as it is, and a store
        // cleared meanwhile needs no refresh.
        if (programme.universityLogoUrl == null &&
            generation == _store.generation) {
          unawaited(load(refresh: true));
        }
      }
      return const Right(SaveOutcome.saved);
    } on Object catch (e) {
      rollBack();
      _logger.warning('Save failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, RemoveOutcome>> remove(int programmeId) async {
    final generation = _store.generation;
    // Null when the list isn't loaded or lacks the programme: the call
    // still goes, so the server ends up without it either way.
    final removed = _store.removeOptimistic(programmeId);
    try {
      await _remote.remove(programmeId);
      if (removed != null) {
        _store.completeRemove(programmeId, generation: generation);
      }
      return const Right(RemoveOutcome.removed);
    } on Object catch (e) {
      if (removed != null) {
        _store.restore(removed.row, removed.index, generation: generation);
      }
      _logger.warning('Remove failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  static Failure _failureOf(Object e) => switch (e) {
    // Nothing passes a cancel token; treated as unknown rather than crash
    // the mapper.
    RequestCancelledException() => const Failure.unknown(),
    AppException() => mapExceptionToFailure(e),
    _ => const Failure.unknown(),
  };
}
