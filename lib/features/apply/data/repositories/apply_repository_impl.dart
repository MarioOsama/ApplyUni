import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/apply_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The [ApplyRepository] over the application endpoints (spec 006,
/// research R7; contracts/apply-saved-api.md §2.1).
///
/// Replies map as captured on 2026-11-10:
/// - 200 → [ApplicationSent];
/// - 400 problem details → `ValidationFailure` keyed `fullName`, `phone`,
///   `universityIds` (the server writes `FullName`, `Phone`,
///   `UniversityIds`);
/// - 400 "One or more selected universities were not found." →
///   [UniversitiesGone];
/// - 5xx and any other status → `ServerFailure`; no connection, timeouts
///   and 401 as 003 maps them.
///
/// `getPastApplications` maps its failures the same way; "No application
/// yet." is already an empty list in the data source (research R8).
///
/// Nothing here throws, and only exception types are logged: the body
/// holds the student's name and phone (FR-033).
class ApplyRepositoryImpl implements ApplyRepository {
  /// Creates the repository.
  const ApplyRepositoryImpl({
    required ApplyRemoteDataSource remote,
    required AppLogger logger,
  }) : _remote = remote,
       _logger = logger;

  final ApplyRemoteDataSource _remote;
  final AppLogger _logger;

  /// The server's message when a university in the send doesn't exist.
  static const String universitiesNotFoundMessage =
      'One or more selected universities were not found.';

  @override
  Future<Either<Failure, ApplyOutcome>> submit(ApplyParams params) async {
    try {
      final reply = await _remote.submit(ApplyRequestModel.fromParams(params));
      return Right(
        ApplicationSent(
          applicationId: reply.id,
          universityIds: reply.universityIds,
        ),
      );
    } on ServerException catch (e) {
      if (e.statusCode == 400 &&
          e.message?.trim() == universitiesNotFoundMessage) {
        return const Right(UniversitiesGone());
      }
      _logger.warning('Apply failed: ServerException(${e.statusCode})');
      return Left(mapExceptionToFailure(e));
    } on ValidationException catch (e) {
      return Left(
        Failure.validation(
          fieldErrors: {
            for (final MapEntry(:key, :value) in e.fieldErrors.entries)
              _lowerCamel(key): value,
          },
          traceId: e.traceId,
        ),
      );
    } on Object catch (e) {
      _logger.warning('Apply failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, List<PastApplication>>> getPastApplications() async {
    try {
      final records = await _remote.getPastApplications();
      return Right([for (final record in records) record.toEntity()]);
    } on Object catch (e) {
      _logger.warning('Past applications failed: ${e.runtimeType}');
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

  // "FullName" → "fullName", as the app names its fields.
  static String _lowerCamel(String key) =>
      key.isEmpty ? key : key[0].toLowerCase() + key.substring(1);
}
