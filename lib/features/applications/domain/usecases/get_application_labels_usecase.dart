import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [GetApplicationLabelsUseCase] is asked.
class GetApplicationLabelsParams extends Equatable {
  /// Creates the params.
  const GetApplicationLabelsParams({
    required this.departmentId,
    this.programmeId,
  });

  /// The application's department, which the catalogue's fields hold.
  final int departmentId;

  /// The application's first programme, whose level the card shows; null
  /// for an application with no items (only the field is looked up).
  final int? programmeId;

  @override
  List<Object?> get props => [departmentId, programmeId];
}

/// The card's field and level from the catalogue (spec 007, research R4).
///
/// It never fails: a lookup that fails, or finds nothing, leaves its label
/// null, and the card leaves it out (FR-006). The result is always `Right`.
class GetApplicationLabelsUseCase
    implements UseCase<ApplicationLabels, GetApplicationLabelsParams> {
  /// Creates the use case.
  const GetApplicationLabelsUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  @override
  Future<Either<Failure, ApplicationLabels>> call(
    GetApplicationLabelsParams params,
  ) async {
    // Independent lookups; fields are cached, so this costs one request at
    // most (the programme's).
    final results = await Future.wait<Object?>([
      _fieldName(params.departmentId),
      _level(params.programmeId),
    ]);
    return Right(
      ApplicationLabels(
        fieldName: results[0] as String?,
        level: results[1] as Level?,
      ),
    );
  }

  // The field that holds the department, by the name the catalogue shows:
  // never the application reply's capitalised department name.
  Future<String?> _fieldName(int departmentId) async {
    try {
      final result = await _catalogue.getFields();
      final fields = result.getOrElse((_) => const <Field>[]);
      for (final field in fields) {
        if (field.departmentIds.contains(departmentId)) {
          return field.displayName;
        }
      }
    } on Object {
      // A lookup that fails is a missing label, not an error.
    }
    return null;
  }

  // The programme's level, as the catalogue's `Level` with both names so
  // the card picks by locale. A level the list lacks falls back to the
  // programme's own `{id, name}`; a programme that isn't found, or a failed
  // lookup, leaves no level.
  Future<Level?> _level(int? programmeId) async {
    if (programmeId == null) return null;
    try {
      final lookup = await _catalogue.getProgramme(programmeId);
      final found = lookup.toNullable();
      if (found is! ProgrammeFound) return null;
      final ref = found.programme.level;
      final levels = (await _catalogue.getLevels()).toNullable();
      if (levels == null) return null;
      for (final level in levels) {
        if (level.id == ref.id) return level;
      }
      return Level(id: ref.id, nameEn: ref.name);
    } on Object {
      return null;
    }
  }
}
