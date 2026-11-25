import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:fpdart/fpdart.dart';

/// The student's sent applications, kept for the life of the session (spec
/// 007, data-model §1.3).
///
/// Nothing here throws: failures come back as the left side.
abstract interface class ApplicationsRepository {
  /// The student's applications, newest first as the server sends them.
  ///
  /// With [refresh] false, the copy in memory when it is there and not
  /// stale; otherwise, and always with [refresh] true, a new request. A
  /// failed load is not kept, and leaves any copy in memory as it was.
  Future<Either<Failure, List<ApplicationSummary>>> getApplications({
    bool refresh = false,
  });

  /// Says the list in memory is out of date: the next plain read asks the
  /// server again.
  void markStale();

  /// Emits each time the applications changed (after a send), once the copy
  /// is already marked stale. Broadcast.
  Stream<void> get changes;
}
