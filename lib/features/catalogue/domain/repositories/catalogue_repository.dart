import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:fpdart/fpdart.dart';

/// The public catalogue: universities, levels, fields and programmes (spec
/// 005, data-model §2).
///
/// Every method returns a `Failure` on the left instead of throwing. Loads
/// are kept in a session cache, shared by everyone on the device because
/// the catalogue is public; `refresh` replaces the cached value (research
/// R3).
abstract interface class CatalogueRepository {
  /// Explore's universities, visible levels, fields, total and per-level
  /// counts.
  Future<Either<Failure, ExploreOverview>> getExploreOverview({
    bool refresh = false,
  });

  /// Every university, in catalogue order.
  Future<Either<Failure, List<University>>> getUniversities({
    bool refresh = false,
  });

  /// The university with [id] from the list, or [UniversityNotFound].
  Future<Either<Failure, UniversityLookup>> getUniversity(int id);

  /// A field's programmes grouped by university, at [levelId] (null =
  /// every level); null when no field has [fieldId].
  Future<Either<Failure, FieldResults?>> getFieldResults(
    int fieldId,
    int? levelId, {
    bool refresh = false,
  });

  /// One page of a university's programmes at [levelId] (null = every
  /// level). Not cached: each opening reads it again.
  Future<Either<Failure, ProgrammePage>> getUniversityProgrammes(
    int universityId,
    int? levelId,
    int page,
  );

  /// The programme with [id] and its listed university, or
  /// [ProgrammeNotFound].
  Future<Either<Failure, ProgrammeLookup>> getProgramme(
    int id, {
    bool refresh = false,
  });

  /// Every programme at [levelId] whose name contains [name], case
  /// ignored, from every page, in catalogue order (spec 006, research R6).
  ///
  /// It is a substring match: callers keep the exact names they want.
  /// Cached per name as sent (trimmed, case ignored) and level.
  Future<Either<Failure, List<Programme>>> searchProgrammes(
    String name,
    int levelId,
  );

  /// Every catalogue level in study order, hidden ones included.
  Future<Either<Failure, List<Level>>> getLevels();

  /// Every field, in catalogue order.
  Future<Either<Failure, List<Field>>> getFields();
}
