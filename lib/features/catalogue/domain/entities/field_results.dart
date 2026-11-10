import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:equatable/equatable.dart';

/// A field's programmes, grouped by university (spec 005 U.2, data-model §1,
/// research R6).
class FieldResults extends Equatable {
  /// Creates a [FieldResults].
  const FieldResults({
    required this.field,
    required this.levelId,
    required this.groups,
  });

  /// The field.
  final Field field;

  /// The chosen level's id; null = every level.
  final int? levelId;

  /// One group per university, in the universities list's order; the
  /// universities missing from the list come last, by name.
  final List<UniversityProgrammes> groups;

  /// How many universities offer the field: `groups.length`.
  int get universityCount => groups.length;

  /// How many programmes the groups hold together.
  int get programmeCount =>
      groups.fold(0, (sum, group) => sum + group.programmes.length);

  @override
  List<Object?> get props => [field, levelId, groups];
}

/// One university's programmes in a field.
class UniversityProgrammes extends Equatable {
  /// Creates a [UniversityProgrammes].
  const UniversityProgrammes({
    required this.university,
    required this.listed,
    required this.programmes,
  });

  /// How many programmes a U.2 card shows before "+ {n} more".
  static const int previewCount = 2;

  /// The university, as the programmes name it.
  final UniversityRef university;

  /// The university from the list, or null when it isn't listed.
  final University? listed;

  /// Its programmes in the field, in catalogue order.
  final List<Programme> programmes;

  /// What U.2 shows at first: `programmes.take(2)`.
  List<Programme> get preview => programmes.take(previewCount).toList();

  /// How many more "+ {n} more" offers: 0 when everything shows.
  int get moreCount =>
      programmes.length > previewCount ? programmes.length - previewCount : 0;

  @override
  List<Object?> get props => [university, listed, programmes];
}
