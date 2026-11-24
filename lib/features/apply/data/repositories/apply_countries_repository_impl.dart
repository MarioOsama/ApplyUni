import 'dart:async';

import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/apply_countries_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The [ApplyCountriesRepository] over `Dropdowns/Countries` (spec 006,
/// research R17; contracts/apply-saved-api.md §2.3).
///
/// The parsed list is kept in memory for the session, so the form asks the
/// server once. A failed load is not kept: the next call asks again.
/// Concurrent calls share one request. Nothing here throws.
///
/// The list is not personal data: it is dropped on sign-out (a clean slate
/// for the next student) and kept when the session expires (the same student
/// returns).
class ApplyCountriesRepositoryImpl
    implements ApplyCountriesRepository, UserDataScope {
  /// Creates the repository.
  ApplyCountriesRepositoryImpl({
    required ApplyRemoteDataSource remote,
    required AppLogger logger,
  }) : _remote = remote,
       _logger = logger;

  final ApplyRemoteDataSource _remote;
  final AppLogger _logger;

  List<ApplyCountry>? _cached;
  Future<Either<Failure, List<ApplyCountry>>>? _inFlight;
  int _generation = 0;

  @override
  Future<Either<Failure, List<ApplyCountry>>> getCountries() {
    final cached = _cached;
    if (cached != null) return Future.value(Right(cached));
    return _inFlight ??= _load();
  }

  Future<Either<Failure, List<ApplyCountry>>> _load() async {
    final generation = _generation;
    final result = await _fetch();
    // A sign-out while the request was out already cleared `_inFlight`: its
    // answer is not kept.
    if (generation == _generation) {
      _inFlight = null;
      result.map((list) => _cached = list);
    }
    return result;
  }

  Future<Either<Failure, List<ApplyCountry>>> _fetch() async {
    try {
      final models = await _remote.getCountries();
      return Right(List.unmodifiable([for (final m in models) m.toEntity()]));
    } on Object catch (e) {
      _logger.warning('Countries failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  static Failure _failureOf(Object e) => switch (e) {
    RequestCancelledException() => const Failure.unknown(),
    AppException() => mapExceptionToFailure(e),
    _ => const Failure.unknown(),
  };

  @override
  Future<void> onSignedOut() async {
    _generation++;
    _cached = null;
    _inFlight = null;
  }

  @override
  Future<void> onSessionExpired() async {
    // Kept: the list isn't the student's data and the same student returns.
  }
}
