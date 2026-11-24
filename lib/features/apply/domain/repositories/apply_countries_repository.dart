import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:fpdart/fpdart.dart';

/// The countries the server accepts for an application (spec 006,
/// contracts/apply-saved-api.md §2.3; research R17). It never throws.
// A contract in domain, implemented in data and mocked in tests.
// ignore: one_member_abstracts
abstract interface class ApplyCountriesRepository {
  /// The server's countries, in the server's order; an empty list when it
  /// answers with none. Left as the data layer maps failures.
  Future<Either<Failure, List<ApplyCountry>>> getCountries();
}
