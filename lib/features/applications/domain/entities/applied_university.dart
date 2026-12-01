import 'package:equatable/equatable.dart';

/// One university an application was sent to, with the programme sent
/// there (spec 007, data-model §1.1).
///
/// The names and the logo come from the server's reply and may be missing:
/// the screens leave a missing one out.
class AppliedUniversity extends Equatable {
  /// Creates an [AppliedUniversity].
  const AppliedUniversity({
    required this.universityId,
    required this.programmeId,
    this.programmeName,
    this.universityName,
    this.logoUrl,
  });

  /// The university's catalogue id.
  final int universityId;

  /// The programme's catalogue id at that university.
  final int programmeId;

  /// The programme's name as the application carries it.
  final String? programmeName;

  /// The university's name as the application carries it.
  final String? universityName;

  /// The university's logo address, as sent (relative or absolute).
  final String? logoUrl;

  @override
  List<Object?> get props => [
    universityId,
    programmeId,
    programmeName,
    universityName,
    logoUrl,
  ];

  // The names say where the student applied (FR-030): ids only.
  @override
  String toString() =>
      'AppliedUniversity(universityId: $universityId, '
      'programmeId: $programmeId)';
}
