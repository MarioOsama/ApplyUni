import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:equatable/equatable.dart';

/// A university and the first page of its programmes (spec 005 U.7,
/// data-model §1, research R8).
class UniversityDetails extends Equatable {
  /// Creates a [UniversityDetails].
  const UniversityDetails({
    required this.university,
    required this.programmes,
    required this.startLevelId,
  });

  /// The university.
  final University university;

  /// The first page at [startLevelId].
  final ProgrammePage programmes;

  /// The level the section actually started on: the asked one, or null
  /// (every level) when the university has nothing at it.
  final int? startLevelId;

  @override
  List<Object?> get props => [university, programmes, startLevelId];
}
