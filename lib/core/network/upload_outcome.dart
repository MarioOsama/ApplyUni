import 'package:equatable/equatable.dart';

/// The result of an upload that did not fail (research R4).
///
/// A cancellation is a normal outcome, not a `Failure`, so upload use cases
/// return `Either<Failure, UploadOutcome<T>>`.
sealed class UploadOutcome<T> extends Equatable {
  const UploadOutcome();
}

/// The upload finished and the server returned [value].
final class UploadCompleted<T> extends UploadOutcome<T> {
  /// Creates an [UploadCompleted] holding [value].
  const UploadCompleted(this.value);

  /// The parsed server response.
  final T value;

  @override
  List<Object?> get props => [value];
}

/// The user cancelled the upload. Carries no error message.
final class UploadCancelled<T> extends UploadOutcome<T> {
  /// Creates an [UploadCancelled].
  const UploadCancelled();

  @override
  List<Object?> get props => const [];
}
