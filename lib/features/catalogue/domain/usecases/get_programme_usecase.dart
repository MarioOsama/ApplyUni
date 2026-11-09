import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Loads a programme and its listed university for P.1 and P.6 (spec 005,
/// research R10).
class GetProgrammeUseCase implements UseCase<ProgrammeLookup, ProgrammeParams> {
  /// Creates the use case.
  const GetProgrammeUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  @override
  Future<Either<Failure, ProgrammeLookup>> call(ProgrammeParams params) =>
      _catalogue.getProgramme(params.programmeId, refresh: params.refresh);
}
