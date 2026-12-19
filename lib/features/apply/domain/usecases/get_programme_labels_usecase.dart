import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/catalogue/domain/repositories/catalogue_repository.dart';

/// Reads the catalogue's levels and fields for [ProgrammeLabels] (spec 006,
/// AP.6).
///
/// Explore loads both first, so they usually come from the catalogue's
/// cache. The names are only labels: a failed load gives empty lists, never
/// an error, and the sheet shows the programme's own names.
class GetProgrammeLabelsUseCase {
  /// Creates the use case over the catalogue.
  GetProgrammeLabelsUseCase(this._catalogue);

  final CatalogueRepository _catalogue;

  /// The labels; each list is empty when it couldn't be read.
  Future<ProgrammeLabels> call() async {
    final (levels, fields) = await (
      _catalogue.getLevels(),
      _catalogue.getFields(),
    ).wait;
    return ProgrammeLabels(
      levels: levels.getOrElse((_) => const []),
      fields: fields.getOrElse((_) => const []),
    );
  }
}
