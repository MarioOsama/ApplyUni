import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:fpdart/fpdart.dart';

/// The student's Saved list, kept on their account and mirrored in memory
/// for the life of the session (spec 006, research R9).
///
/// Nothing here throws: failures come back as the left side.
abstract interface class SavedRepository {
  /// The list's state now.
  SavedState get current;

  /// The state after every change. A listener reads [current] for the
  /// state it missed.
  Stream<SavedState> watch();

  /// The saved programmes, newest first.
  ///
  /// Loaded and not [refresh]: the list in memory, no call. Concurrent
  /// calls share one request; [refresh] always makes a new one.
  ///
  /// A failure leaves the state `SavedFailed`, except when a list was
  /// already loaded and this was a [refresh]: then that list stays (the
  /// page shows a snackbar) and only the result carries the failure.
  Future<Either<Failure, List<SavedProgramme>>> load({bool refresh = false});

  /// Saves [programme] at position [at] of the list (0 is the top; Undo of
  /// a removal passes the row's old index).
  ///
  /// The row goes in at once and is rolled back if the server says no.
  /// Already saved: `saved`, no call. The list not loaded yet: the server
  /// is still called, the list left alone.
  Future<Either<Failure, SaveOutcome>> save(
    SavedProgramme programme, {
    int at = 0,
  });

  /// Removes programme [programmeId] from the list.
  ///
  /// The row goes at once and returns to its place if the server fails.
  Future<Either<Failure, RemoveOutcome>> remove(int programmeId);
}
