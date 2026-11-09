import 'package:equatable/equatable.dart';

/// The `{id, name}` of the university a programme belongs to (spec 005,
/// data-model §1).
///
/// Its id may be missing from the universities list (university 37 today):
/// the screens then show the name only, with no link (FR-003).
class UniversityRef extends Equatable {
  /// Creates a [UniversityRef].
  const UniversityRef({required this.id, required this.name});

  /// The university's catalogue id.
  final int id;

  /// The university's name as sent, trimmed.
  final String name;

  @override
  List<Object?> get props => [id, name];
}
