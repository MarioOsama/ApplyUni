import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/apply_countries_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Reads the countries the server accepts for an application (spec 006,
/// research R17). Not the app's own country names (`LoadCountriesUseCase`
/// in `core/utils/`).
class GetApplyCountriesUseCase
    implements UseCase<List<ApplyCountry>, NoParams> {
  /// Creates the use case.
  const GetApplyCountriesUseCase(this._repository);

  final ApplyCountriesRepository _repository;

  @override
  Future<Either<Failure, List<ApplyCountry>>> call(NoParams params) =>
      _repository.getCountries();
}
