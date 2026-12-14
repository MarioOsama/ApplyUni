import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/features/contact/data/datasources/contact_remote_data_source.dart';
import 'package:apply_uni_app/features/contact/data/models/contact_request_model.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:apply_uni_app/features/contact/domain/repositories/contact_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The [ContactRepository] over `ContactUs/PostContactUs` (spec 009 R11).
///
/// Nothing here throws, and only the exception type is logged, never the
/// name, phone or text (FR-062).
class ContactRepositoryImpl implements ContactRepository {
  /// Creates the repository. [storage] tells whether a session exists.
  const ContactRepositoryImpl({
    required ContactRemoteDataSource remote,
    required SecureStorageService storage,
    required AppLogger logger,
  }) : _remote = remote,
       _storage = storage,
       _logger = logger;

  final ContactRemoteDataSource _remote;
  final SecureStorageService _storage;
  final AppLogger _logger;

  @override
  Future<Either<Failure, ContactOutcome>> send(ContactMessage message) async {
    // Read before the request: a 401 for a signed-in student makes the
    // error interceptor start the session-expired flow, which clears the
    // token, so reading it afterwards could take that student for a guest.
    final hadSession = await _hasSession();
    try {
      await _remote.send(ContactRequestModel.fromEntity(message));
      return const Right(ContactOutcome.sent);
    } on UnauthorizedException {
      // No session: the server needs an account (CT.9), and there is no
      // session to expire. With one, 003's expiry flow already started.
      return hadSession
          ? const Left(Failure.unauthorized())
          : const Right(ContactOutcome.needsAccount);
    } on Object catch (e) {
      _logger.warning('Contact send failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  // A store that can't be read means no session, as for the auth
  // interceptor, which then sends no token either.
  Future<bool> _hasSession() async {
    try {
      final token = await _storage.readToken();
      return token != null && token.isNotEmpty;
    } on Object {
      return false;
    }
  }

  static Failure _failureOf(Object e) => switch (e) {
    // Nothing passes a cancel token to this call; treated as unknown rather
    // than let the mapper throw.
    RequestCancelledException() => const Failure.unknown(),
    AppException() => mapExceptionToFailure(e),
    _ => const Failure.unknown(),
  };
}
