import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Finds the programmes named like the subject at its level, so apply can
/// tell which universities offer it (spec 006, research R6).
class SearchProgrammesUseCase
    implements UseCase<List<Programme>, SearchProgrammesParams> {
  /// Creates the use case.
  const SearchProgrammesUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  @override
  Future<Either<Failure, List<Programme>>> call(
    SearchProgrammesParams params,
  ) => _catalogue.searchProgrammes(params.name, params.levelId);
}
