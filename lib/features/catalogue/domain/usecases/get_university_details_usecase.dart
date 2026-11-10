import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_details.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Loads a university and the first page of its programmes for U.7 (spec
/// 005, research R8). Null on the right means the university isn't in the
/// catalogue (U.10).
///
/// The section starts on the level passed along. When the university has
/// nothing at that level, it starts on every level instead (FR-016), and
/// [UniversityDetails.startLevelId] says which one was used.
class GetUniversityDetailsUseCase
    implements UseCase<UniversityDetails?, UniversityDetailsParams> {
  /// Creates the use case.
  const GetUniversityDetailsUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  @override
  Future<Either<Failure, UniversityDetails?>> call(
    UniversityDetailsParams params,
  ) async {
    final lookup = await _catalogue.getUniversity(params.universityId);
    switch (lookup) {
      case Left(:final value):
        return Left(value);
      case Right(value: UniversityNotFound()):
        return const Right(null);
      case Right(value: UniversityFound(:final university)):
        final levelId = params.levelId;
        if (levelId != null) {
          final atLevel = await _catalogue.getUniversityProgrammes(
            university.id,
            levelId,
            1,
          );
          switch (atLevel) {
            case Left(:final value):
              return Left(value);
            case Right(:final value) when value.total > 0:
              return Right(
                UniversityDetails(
                  university: university,
                  programmes: value,
                  startLevelId: levelId,
                ),
              );
            case Right():
              break;
          }
        }
        final everyLevel = await _catalogue.getUniversityProgrammes(
          university.id,
          null,
          1,
        );
        return everyLevel.map(
          (page) => UniversityDetails(
            university: university,
            programmes: page,
            startLevelId: null,
          ),
        );
    }
  }
}
