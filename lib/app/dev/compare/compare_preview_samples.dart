import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_samples.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';

/// The programmes the Saved and Compare previews use (spec 006, T079): the
/// Catalogue screens' samples, 101 – 106, and one more the catalogue no
/// longer has (the left-the-catalogue notice).
abstract final class ComparePreviewSamples {
  /// A programme the stub catalogue answers "not found" for.
  static const Programme gone = Programme(
    id: 107,
    name: 'Bachelor of Marine Biology',
    university: UniversityRef(id: 2, name: 'جامعة مالايا (UM)'),
    level: LevelRef(id: 5, name: 'Bachelor'),
    departmentId: 90,
    departmentName: 'BIOLOGY',
    duration: DurationYears(3),
    fee: r'6000 $',
  );

  /// The programme with [id]: a catalogue sample, or [gone] for 107.
  static Programme programme(int id) => id == gone.id
      ? gone
      : CataloguePreviewSamples.programmes.firstWhere((p) => p.id == id);

  /// The comparison's entries for [ids], in order, with no logos (an image
  /// would be a request, and the previews send none).
  static List<ComparedProgramme> compared(List<int> ids) => [
    for (final id in ids) ComparedProgramme(programme: programme(id)),
  ];
}
