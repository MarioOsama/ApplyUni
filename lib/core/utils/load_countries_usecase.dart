import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:fpdart/fpdart.dart';

/// Loads the [CountryCatalog] once and keeps it, so forms get the country
/// list without touching the asset bundle (spec 003, CLAUDE.md §4).
///
/// A failed load is not kept: the next call tries again.
class LoadCountriesUseCase implements UseCase<CountryCatalog, NoParams> {
  /// Creates the use case over [load], which reads the catalog, usually
  /// `() => CountryCatalog.load(rootBundle)`.
  LoadCountriesUseCase(Future<CountryCatalog> Function() load) : _load = load;

  final Future<CountryCatalog> Function() _load;
  Future<CountryCatalog>? _pending;

  @override
  Future<Either<Failure, CountryCatalog>> call(NoParams params) async {
    final pending = _pending ??= _load();
    try {
      return Right(await pending);
    } on Object {
      // Only drop the load this call made; a newer one may have started.
      if (identical(_pending, pending)) _pending = null;
      return const Left(Failure.cache());
    }
  }
}
