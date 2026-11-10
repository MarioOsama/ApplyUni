import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Loads every university, for the Universities list and search (spec 005
/// U.4–U.6).
class GetUniversitiesUseCase
    implements UseCase<List<University>, RefreshParams> {
  /// Creates the use case.
  const GetUniversitiesUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  @override
  Future<Either<Failure, List<University>>> call(RefreshParams params) =>
      _catalogue.getUniversities(refresh: params.refresh);
}
