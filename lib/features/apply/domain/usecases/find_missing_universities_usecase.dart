import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Which of the picked universities the catalogue no longer has, after the
/// server answered that some don't exist (spec 006 FR-034, research R7).
///
/// It reads the universities list again rather than from the session's
/// cache, which would still hold a university the server just dropped. Only
/// universities that were on the list can be judged: one that never was
/// (`isListed: false`, such as 005's university 37) is never reported
/// missing.
class FindMissingUniversitiesUseCase {
  /// Creates the use case over the catalogue.
  const FindMissingUniversitiesUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  /// The ids, in [offerings]' order, of the listed ones the list no longer
  /// has; a failure when the list can't be read.
  Future<Either<Failure, List<int>>> call(List<Offering> offerings) async {
    final result = await _catalogue.getUniversities(refresh: true);
    return result.map((universities) {
      final listed = {for (final u in universities) u.id};
      return [
        for (final o in offerings)
          if (o.isListed && !listed.contains(o.universityId)) o.universityId,
      ];
    });
  }
}
