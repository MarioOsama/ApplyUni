import 'package:equatable/equatable.dart';

/// One application, ready to send (spec 006 FR-014, data-model §2.4).
///
/// It holds personal data: [toString] names no value (FR-033).
class ApplyParams extends Equatable {
  /// Creates an [ApplyParams].
  ApplyParams({
    required this.fullName,
    required this.phoneE164,
    required this.programmeId,
    required this.programmeName,
    required List<int> universityIds,
  }) : universityIds = List.unmodifiable(universityIds);

  /// The full name, trimmed.
  final String fullName;

  /// The full international number with its country code, such as
  /// `+201012345678`: the code goes inside the phone, and the separate
  /// country code is never sent (research R2; Maro, 2026-11-10).
  final String phoneE164;

  /// The selection's programme record (its subject).
  final int programmeId;

  /// That record's name, as the catalogue spells it.
  final String programmeName;

  /// The picked universities, in the order picked.
  final List<int> universityIds;

  @override
  List<Object?> get props => [
    fullName,
    phoneE164,
    programmeId,
    programmeName,
    universityIds,
  ];

  @override
  String toString() =>
      'ApplyParams(programmeId: $programmeId, '
      'universities: ${universityIds.length})';
}
