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
/// research R16, R17; contracts/apply-saved-api.md §2.1, captured
/// 2026-11-21 and 2026-11-22).
///
/// Errors are the plain envelope `{success: false, message}`, so a 400 is
/// told apart by its message, which is matched and never shown:
/// - 200 → [ApplicationSent];
/// - "Invalid items: …university not found." / "…program not found." →
///   [UniversitiesGone];
/// - "Full name is required." → `ValidationFailure` keyed `fullName`;
/// - "Select at least one program and university." → `ValidationFailure`
///   keyed `universities`;
/// - "Unknown country code '…'." (matched by its prefix) →
///   `ValidationFailure` keyed `country`;
/// - every other 400 ("does not belong to …"), 5xx and any other status →
///   `ServerFailure`; no connection, timeouts and 401 as 003 maps them;
/// - a 400 problem+json (not seen since the change) keeps its
///   `ValidationFailure`, keys lower-camel.
///
/// Nothing here throws, and only exception types and status codes are
/// logged: the body holds the student's name and phone (FR-033).
class ApplyRepositoryImpl implements ApplyRepository {
  /// Creates the repository.
  const ApplyRepositoryImpl({
    required ApplyRemoteDataSource remote,
    required AppLogger logger,
  }) : _remote = remote,
       _logger = logger;

  final ApplyRemoteDataSource _remote;
  final AppLogger _logger;

  static const String _invalidItemsPrefix = 'Invalid items:';
  static const List<String> _goneSuffixes = [
    'university not found.',
    'program not found.',
  ];
  static const String _unknownCountryPrefix = 'Unknown country code';
  static const String _fullNameMessage = 'Full name is required.';
  static const String _noItemsMessage =
      'Select at least one program and university.';

  @override
  Future<Either<Failure, ApplyOutcome>> submit(ApplyParams params) async {
    try {
      final reply = await _remote.submit(ApplyRequestModel.fromParams(params));
      return Right(
        ApplicationSent(
          applicationId: reply.applicationId,
          universityIds: reply.universityIds,
        ),
      );
    } on ServerException catch (e) {
      _logger.warning('Apply failed: ServerException(${e.statusCode})');
      return _rejection(e);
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

  // The 400s the app can act on; everything else is a server failure.
  static Either<Failure, ApplyOutcome> _rejection(ServerException e) {
    final message = e.message?.trim();
    if (e.statusCode == 400 && message != null) {
      final lower = message.toLowerCase();
      if (lower.startsWith(_invalidItemsPrefix.toLowerCase()) &&
          _goneSuffixes.any(lower.endsWith)) {
        return const Right(UniversitiesGone());
      }
      if (lower == _fullNameMessage.toLowerCase()) {
        return Left(_invalid('fullName', message));
      }
      if (lower == _noItemsMessage.toLowerCase()) {
        return Left(_invalid('universities', message));
      }
      if (lower.startsWith(_unknownCountryPrefix.toLowerCase())) {
        return Left(_invalid('country', message));
      }
    }
    return Left(mapExceptionToFailure(e));
  }

  static Failure _invalid(String field, String message) => Failure.validation(
    fieldErrors: {
      field: [message],
    },
  );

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
