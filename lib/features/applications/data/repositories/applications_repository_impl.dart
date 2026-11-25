import 'dart:async';

import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/features/applications/data/datasources/applications_remote_data_source.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/repositories/applications_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The [ApplicationsRepository] over `GET Application/mine` and
/// `GET Application/{id}` (spec 007, contracts/applications-documents-api.md).
///
/// One copy of the list is kept in memory per session. It is the student's
/// personal data, so it is dropped on sign-out and on expiry. A failed load
/// is not kept. Nothing here throws, and only exception types are logged:
/// never a name.
///
/// It listens to the core [ApplicationsChangedNotifier] from its
/// constructor: a send marks the copy stale and then tells [changes]. Call
/// [dispose] to stop listening.
class ApplicationsRepositoryImpl
    implements ApplicationsRepository, UserDataScope {
  /// Creates the repository and starts listening to [notifier].
  ApplicationsRepositoryImpl({
    required ApplicationsRemoteDataSource remote,
    required ApplicationsChangedNotifier notifier,
    required AppLogger logger,
  }) : _remote = remote,
       _logger = logger {
    _notifierSubscription = notifier.changes.listen((_) => _onChanged());
  }

  final ApplicationsRemoteDataSource _remote;
  final AppLogger _logger;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  late final StreamSubscription<void> _notifierSubscription;

  List<ApplicationSummary>? _cached;
  Future<Either<Failure, List<ApplicationSummary>>>? _inFlight;

  // Bumped when the student leaves: an answer to a request made before is
  // not kept, so one student's applications never reach the next.
  int _generation = 0;

  // Bumped by every request: when answers arrive out of order, only the
  // latest request's answer is kept.
  int _requests = 0;

  // Bumped by every stale mark. The copy is fresh while [_freshAt] equals
  // it: a request records the mark's value when it starts, so an answer to
  // a request that began before a send never clears the mark.
  int _staleMarks = 0;
  int _freshAt = 0;

  // The request in flight started before the latest stale mark: it can't
  // be shared with a plain read.
  int _inFlightMark = 0;

  bool get _isStale => _freshAt != _staleMarks;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  void markStale() => _staleMarks++;

  @override
  Future<Either<Failure, List<ApplicationSummary>>> getApplications({
    bool refresh = false,
  }) {
    if (!refresh) {
      final cached = _cached;
      if (cached != null && !_isStale) return Future.value(Right(cached));
      // Concurrent plain reads share a request, unless a send landed after
      // it began: that answer may lack the new application.
      final inFlight = _inFlight;
      if (inFlight != null && _inFlightMark == _staleMarks) return inFlight;
    }
    return _inFlight = _load();
  }

  Future<Either<Failure, List<ApplicationSummary>>> _load() async {
    final generation = _generation;
    final request = ++_requests;
    final mark = _staleMarks;
    _inFlightMark = mark;
    final result = await _fetch();
    final isLatest = generation == _generation && request == _requests;
    if (isLatest) {
      _inFlight = null;
      result.map((applications) {
        _cached = applications;
        _freshAt = mark;
      });
    }
    return result;
  }

  Future<Either<Failure, List<ApplicationSummary>>> _fetch() async {
    try {
      final mine = await _remote.getMine();
      return Right(List.unmodifiable(mine.toEntity()));
    } on Object catch (e) {
      // The type only: a message could hold a name.
      _logger.warning('Applications failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  // Not cached, and apart from the list's copy, generation and stale logic.
  // The cubit that asks is scoped to its page, so an answer that lands after
  // sign-out reaches a page that is gone and nothing is kept for the next
  // student.
  @override
  Future<Either<Failure, ApplicationLookup>> getApplication(int id) async {
    try {
      final model = await _remote.getApplication(id);
      return Right(
        ApplicationFound(ApplicationDetails(summary: model.toEntity())),
      );
    } on ServerException catch (e) {
      // The status, not the English message: the server answers 404 for a
      // missing id and for another student's id alike (research R3).
      if (e.statusCode == 404) return const Right(ApplicationNotFound());
      return _failed(e);
    } on Object catch (e) {
      return _failed(e);
    }
  }

  Either<Failure, T> _failed<T>(Object e) {
    // The type only: a message could hold a name.
    _logger.warning('Application failed: ${e.runtimeType}');
    return Left(_failureOf(e));
  }

  // Mark first, then tell: a listener that reads at once gets fresh data.
  void _onChanged() {
    markStale();
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  Future<void> onSignedOut() async => _clear();

  @override
  Future<void> onSessionExpired() async => _clear();

  // Never emits on [changes]: a reload after the student left would go out
  // with no session and expire it again.
  void _clear() {
    _generation++;
    _cached = null;
    _inFlight = null;
    _freshAt = _staleMarks;
  }

  /// Stops listening to the notifier and closes [changes]. For teardown and
  /// tests: the app keeps one repository for its lifetime.
  Future<void> dispose() async {
    await _notifierSubscription.cancel();
    await _changes.close();
  }

  static Failure _failureOf(Object e) => switch (e) {
    // Nothing passes a cancel token to this call; treated as unknown rather
    // than let the mapper throw.
    RequestCancelledException() => const Failure.unknown(),
    AppException() => mapExceptionToFailure(e),
    _ => const Failure.unknown(),
  };
}
