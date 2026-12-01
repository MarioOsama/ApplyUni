import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';

/// How one send of a file ended (spec 007, T040).
sealed class UploadAttempt {
  const UploadAttempt();
}

/// The server took the file (a 200). The store builds this itself; the
/// mapper only sees what was thrown.
final class UploadAttemptDone extends UploadAttempt {
  /// Creates an [UploadAttemptDone].
  const UploadAttemptDone();
}

/// The send failed for [failure]; the file is kept for Retry, except after
/// [UploadFailure.sessionExpired].
final class UploadAttemptFailed extends UploadAttempt {
  /// Creates an [UploadAttemptFailed] for [failure].
  const UploadAttemptFailed(this.failure);

  /// Why it failed.
  final UploadFailure failure;
}

/// The server answered 400 and it is neither "too large" nor "Type must be":
/// a plain refusal. The store reads the reason from the list, not from the
/// server's text: for an attachment it may be the limit (research R7a), and
/// otherwise it is [UploadFailure.server].
final class UploadAttemptRefused extends UploadAttempt {
  /// Creates an [UploadAttemptRefused].
  const UploadAttemptRefused();
}

/// The student cancelled: not a failure.
final class UploadAttemptCancelled extends UploadAttempt {
  /// Creates an [UploadAttemptCancelled].
  const UploadAttemptCancelled();
}

/// Turns what `DocumentsRemoteDataSource.upload` threw into the attempt's
/// end.
///
/// A 400 is told apart by the server's message, matched ignoring case: "too
/// large" is [UploadFailure.tooLarge]. "Type must be" means the app sent a
/// type the server doesn't know, a bug of ours, so it is [UploadFailure.server]
/// and is logged with [logger]: only [type] and the reason, never the
/// server's text or the file's name. Any other 400 is an
/// [UploadAttemptRefused]; its text is never read (the attachment limit is
/// told from the list instead). Anything that is not an [AppException] is
/// [UploadFailure.server].
UploadAttempt uploadAttemptOf(
  Object error,
  AppLogger logger, {
  DocumentType? type,
}) {
  switch (error) {
    case RequestCancelledException():
      return const UploadAttemptCancelled();
    case UnauthorizedException():
      return const UploadAttemptFailed(UploadFailure.sessionExpired);
    case TimeoutException():
      return const UploadAttemptFailed(UploadFailure.timeout);
    case NetworkException():
      return const UploadAttemptFailed(UploadFailure.network);
    case ServerException(statusCode: 400, :final message):
      final text = message?.toLowerCase() ?? '';
      if (text.contains('too large')) {
        return const UploadAttemptFailed(UploadFailure.tooLarge);
      }
      if (text.contains('type must be')) {
        logger.error(
          '${type?.name ?? 'Document'} upload refused: '
          'the server does not know the type (app bug)',
        );
        return const UploadAttemptFailed(UploadFailure.server);
      }
      return const UploadAttemptRefused();
    default:
      return const UploadAttemptFailed(UploadFailure.server);
  }
}
