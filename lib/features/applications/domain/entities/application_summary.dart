import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:equatable/equatable.dart';

/// One application the student sent: one card of the list (MA.1; spec 007,
/// data-model §1.1).
class ApplicationSummary extends Equatable {
  /// Creates an [ApplicationSummary].
  const ApplicationSummary({
    required this.id,
    required this.departmentId,
    required this.sentOn,
    required this.universities,
    this.programmeName,
    this.firstProgrammeId,
  });

  /// The application's id.
  final int id;

  /// The department the programme belongs to; the catalogue maps it to a
  /// field for the card's tag.
  final int departmentId;

  /// The day it was sent, as the server wrote it: a local midnight with no
  /// zone conversion (research R4).
  final DateTime sentOn;

  /// The first university's programme name; null when the application has
  /// no items or that item carries no name. Every item of one application
  /// is the same programme (spec 006 FR-002).
  final String? programmeName;

  /// The first item's programme id, used to look up the level; null when
  /// the application has no items.
  final int? firstProgrammeId;

  /// The universities it went to, in the server's order.
  final List<AppliedUniversity> universities;

  @override
  List<Object?> get props => [
    id,
    departmentId,
    sentOn,
    programmeName,
    firstProgrammeId,
    universities,
  ];

  // The programme and university names are the student's application
  // details (FR-030): ids and a count only.
  @override
  String toString() =>
      'ApplicationSummary(id: $id, departmentId: $departmentId, '
      'universities: ${universities.length})';
}
