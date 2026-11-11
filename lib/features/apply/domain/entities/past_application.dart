import 'package:equatable/equatable.dart';

/// An application the student already sent, as far as the duplicate check
/// needs it (spec 006, data-model §2.6; research R8). The list shape behind
/// it is PROVISIONAL.
class PastApplication extends Equatable {
  /// Creates a [PastApplication].
  PastApplication({
    required this.id,
    required this.programmeId,
    required this.programmeName,
    required List<int> universityIds,
  }) : universityIds = List.unmodifiable(universityIds);

  /// The server's id for the record.
  final String id;

  /// The programme record's id, or null when the server sent none or not a
  /// number.
  final int? programmeId;

  /// The programme's name, trimmed.
  final String? programmeName;

  /// The universities the application went to.
  final List<int> universityIds;

  @override
  List<Object?> get props => [id, programmeId, programmeName, universityIds];
}
