import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Loads one page of a university's programmes for P.2 (spec 005, research
/// R9).
class GetUniversityProgrammesUseCase
    implements UseCase<ProgrammePage, UniversityProgrammesParams> {
  /// Creates the use case.
  const GetUniversityProgrammesUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  @override
  Future<Either<Failure, ProgrammePage>> call(
    UniversityProgrammesParams params,
  ) => _catalogue.getUniversityProgrammes(
    params.universityId,
    params.levelId,
    params.page,
  );
}
