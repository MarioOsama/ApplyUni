import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Loads everything Explore shows, as one (spec 005 U.1, research R4).
class GetExploreOverviewUseCase
    implements UseCase<ExploreOverview, RefreshParams> {
  /// Creates the use case.
  const GetExploreOverviewUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  @override
  Future<Either<Failure, ExploreOverview>> call(RefreshParams params) =>
      _catalogue.getExploreOverview(refresh: params.refresh);
}
