import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';

import '../catalogue/catalogue_samples.dart';

/// Small hand-made compare values for tests (spec 006, US8).
abstract final class CompareSamples {
  /// A logo for [entry]'s university.
  static final Uri logo = Uri.parse('https://example.com/apu.png');

  /// The programme [id] as a comparison entry; no logo unless [logoUrl].
  static ComparedProgramme entry(int id, {Uri? logoUrl}) => ComparedProgramme(
    programme: CatalogueSamples.programme(id: id),
    logoUrl: logoUrl,
  );

  /// A comparison of the programmes [ids], in that order.
  static Comparison comparison(List<int> ids) =>
      Comparison.of([for (final id in ids) entry(id)]);
}
