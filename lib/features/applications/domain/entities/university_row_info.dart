import 'package:equatable/equatable.dart';

/// What one university row of MA.2 shows (spec 007, research R4).
///
/// Every value may be missing: the row leaves out a fee that is null, and
/// shows "Unavailable" for a name that is null.
class UniversityRowInfo extends Equatable {
  /// Creates a [UniversityRowInfo].
  const UniversityRowInfo({required this.opensDetails, this.name, this.fee});

  /// The university's name: the catalogue's when it is found, else the
  /// application's own; null when neither is known.
  final String? name;

  /// The programme's yearly fee, as the catalogue sends it (such as
  /// "5800$"); null when unknown.
  final String? fee;

  /// Whether the catalogue has the university, so the row can open its
  /// details page.
  final bool opensDetails;

  @override
  List<Object?> get props => [name, fee, opensDetails];

  // The name and the fee say where the student applied (FR-030).
  @override
  String toString() =>
      'UniversityRowInfo(hasName: ${name != null}, '
      'hasFee: ${fee != null}, opensDetails: $opensDetails)';
}
