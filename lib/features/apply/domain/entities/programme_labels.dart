import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/field_grouping.dart';
import 'package:equatable/equatable.dart';

/// The catalogue's levels and fields, to name a programme's level and field
/// the way Explore does (AP.6's "{field} · {level}"; spec 006).
///
/// Either list may be empty (not loaded, or the load failed); the names then
/// fall back to what the programme itself carries.
class ProgrammeLabels extends Equatable {
  /// Creates the labels from the catalogue's [levels] and [fields].
  const ProgrammeLabels({this.levels = const [], this.fields = const []});

  /// None loaded: every name comes from the programme.
  static const ProgrammeLabels none = ProgrammeLabels();

  /// The catalogue's levels.
  final List<Level> levels;

  /// The catalogue's fields.
  final List<Field> fields;

  /// [programme]'s level from the catalogue's list, for its Arabic name, or
  /// null when the list doesn't have it (use `programme.level.name`).
  Level? levelOf(Programme programme) {
    for (final level in levels) {
      if (level.id == programme.level.id) return level;
    }
    return null;
  }

  /// The field [programme]'s department belongs to, or the department's
  /// own name as a field would read it (as P.1 does before Explore loads).
  String fieldOf(Programme programme) =>
      FieldGrouping.byAnyDepartmentId(
        fields,
        programme.departmentId,
      )?.displayName ??
      FieldGrouping.displayName(programme.departmentName);

  @override
  List<Object?> get props => [levels, fields];
}
