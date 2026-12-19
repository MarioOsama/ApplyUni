import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [GetUniversityRowsUseCase] is asked.
class GetUniversityRowsParams extends Equatable {
  /// Creates the params.
  const GetUniversityRowsParams(this.items);

  /// The universities the application went to, in the server's order.
  final List<AppliedUniversity> items;

  @override
  List<Object?> get props => [items];

  // The items name where the student applied (FR-030): a count only.
  @override
  String toString() => 'GetUniversityRowsParams(items: ${items.length})';
}

/// What each university row of MA.2 shows, from the catalogue (spec 007,
/// research R4).
///
/// The application's reply names the university but has no fee, and the
/// catalogue may no longer list a university the student applied to. So each
/// row asks the catalogue, and what it can't answer stays null: the page
/// shows "Unavailable" for a missing name and leaves out a missing fee.
///
/// It never fails: a lookup that fails, or finds nothing, only leaves its
/// field null. The result is always `Right`, with one row per item in the
/// items' order.
class GetUniversityRowsUseCase
    implements UseCase<List<UniversityRowInfo>, GetUniversityRowsParams> {
  /// Creates the use case.
  const GetUniversityRowsUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  @override
  Future<Either<Failure, List<UniversityRowInfo>>> call(
    GetUniversityRowsParams params,
  ) async {
    // An application has at most 5 universities (spec 006), so asking for
    // all of them at once is cheap.
    final rows = await Future.wait(params.items.map(_row));
    return Right(List.unmodifiable(rows));
  }

  Future<UniversityRowInfo> _row(AppliedUniversity item) async {
    final results = await Future.wait<Object?>([
      _university(item.universityId),
      _fee(item.programmeId),
    ]);
    final university = results[0] as University?;
    return UniversityRowInfo(
      name: _present(university?.name) ?? _present(item.universityName),
      fee: results[1] as String?,
      opensDetails: university != null,
    );
  }

  // The university the catalogue has under [id]; null when it is not found
  // or the lookup fails.
  Future<University?> _university(int id) async {
    try {
      final lookup = (await _catalogue.getUniversity(id)).toNullable();
      return lookup is UniversityFound ? lookup.university : null;
    } on Object {
      // A lookup that fails is a missing value, not an error.
      return null;
    }
  }

  Future<String?> _fee(int programmeId) async {
    try {
      final lookup = (await _catalogue.getProgramme(programmeId)).toNullable();
      return lookup is ProgrammeFound ? _present(lookup.programme.fee) : null;
    } on Object {
      return null;
    }
  }

  // A blank string is a missing value.
  static String? _present(String? value) {
    return value == null || value.trim().isEmpty ? null : value;
  }
}
