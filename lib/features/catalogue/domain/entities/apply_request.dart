import 'package:equatable/equatable.dart';

/// The programme a student wants to apply to, as P.6 receives it from its
/// route and spec 007 takes it over (spec 005 FR-022). Ids only: no
/// personal data.
class ApplyRequest extends Equatable {
  /// Creates an [ApplyRequest].
  const ApplyRequest({required this.programmeId, required this.universityId});

  /// The programme's catalogue id.
  final int programmeId;

  /// Its university's catalogue id.
  final int universityId;

  @override
  List<Object?> get props => [programmeId, universityId];
}
