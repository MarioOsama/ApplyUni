import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';

/// The localized, user-facing message for [failure].
///
/// Every variant maps to one generic message from [l10n]. A [ServerFailure]
/// with a status of 500 or above means the server itself failed
/// (`errorServer`); any lower status means it rejected the request
/// (`errorRequestRejected`).
///
/// The server's own text ([ServerFailure.message], the
/// [ValidationFailure.fieldErrors]) is never returned: it is English-only
/// and not written for users. Features that recognise a specific case map it
/// to their own message before falling back to this function.
String failureMessage(Failure failure, AppLocalizations l10n) {
  // Exhaustive over the sealed type, so a new variant fails to compile here
  // until it gets a message.
  return switch (failure) {
    NetworkFailure() => l10n.errorNetwork,
    TimeoutFailure() => l10n.errorTimeout,
    UnauthorizedFailure() => l10n.errorUnauthorized,
    ServerFailure(:final statusCode) when statusCode >= 500 => l10n.errorServer,
    ServerFailure() => l10n.errorRequestRejected,
    ValidationFailure() => l10n.errorValidation,
    CacheFailure() => l10n.errorStorage,
    UnknownFailure() => l10n.errorUnknown,
  };
}
