import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:equatable/equatable.dart';

/// What looking a university up by id found (spec 005, research R8).
sealed class UniversityLookup extends Equatable {
  const UniversityLookup();

  @override
  List<Object?> get props => const [];
}

/// The university.
final class UniversityFound extends UniversityLookup {
  /// Creates a [UniversityFound].
  const UniversityFound(this.university);

  /// The university.
  final University university;

  @override
  List<Object?> get props => [university];
}

/// The universities list has no university with that id (U.10).
final class UniversityNotFound extends UniversityLookup {
  /// Creates a [UniversityNotFound].
  const UniversityNotFound();
}
