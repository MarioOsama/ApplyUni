import 'package:equatable/equatable.dart';

/// What sending an application did, when it didn't fail (spec 006,
/// data-model §2.5, research R7, R16). Failures stay `Failure`s.
sealed class ApplyOutcome extends Equatable {
  const ApplyOutcome();

  @override
  List<Object?> get props => const [];
}

/// The server accepted the application.
final class ApplicationSent extends ApplyOutcome {
  /// Creates an [ApplicationSent].
  ApplicationSent({
    required this.applicationId,
    required List<int> universityIds,
  }) : universityIds = List.unmodifiable(universityIds);

  /// The server's id for the application.
  final int applicationId;

  /// The universities the server says it went to.
  final List<int> universityIds;

  @override
  List<Object?> get props => [applicationId, universityIds];
}

/// The server answered that a university or a programme in the send is not
/// there any more (400 "Invalid items: …university not found." or "…program
/// not found.", contracts §2.1). Nothing was recorded (FR-034).
final class UniversitiesGone extends ApplyOutcome {
  /// Creates a [UniversitiesGone].
  const UniversitiesGone();
}

/// The device was offline, so nothing was sent (AP.12, FR-016).
///
/// Told apart from a `NetworkFailure`, which a request that was already on
/// its way can end with: then the application may have arrived (FR-018).
final class NotSentOffline extends ApplyOutcome {
  /// Creates a [NotSentOffline].
  const NotSentOffline();
}
