import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Loads a field's programmes grouped by university for U.2 (spec 005,
/// research R6). Null on the right means no field has that id: U.2 then
/// gives way to Explore.
class GetFieldResultsUseCase
    implements UseCase<FieldResults?, FieldResultsParams> {
  /// Creates the use case.
  const GetFieldResultsUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  @override
  Future<Either<Failure, FieldResults?>> call(FieldResultsParams params) =>
      _catalogue.getFieldResults(
        params.fieldId,
        params.levelId,
        refresh: params.refresh,
      );
}
