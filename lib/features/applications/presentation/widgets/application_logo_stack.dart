import 'package:apply_uni_app/core/network/image_url.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:flutter/widgets.dart';

/// The universities' logos of an application card, each one covering the
/// one before it a little (MA.1).
///
/// Shows the first [maxLogos] in the server's order; a university with no
/// logo shows the tile's placeholder. The logos are decorative: the count
/// beside them says how many universities there are. Later logos sit in
/// front, and the stack starts at the reading edge in both directions.
class ApplicationLogoStack extends StatelessWidget {
  /// Creates the stack for [universities], which must not be empty.
  const ApplicationLogoStack({required this.universities, super.key})
    : assert(universities.length > 0, 'An empty stack draws nothing.');

  /// How many logos MA.1 draws, however many universities there are.
  static const int maxLogos = 3;

  /// The universities the application went to, in the server's order.
  final List<AppliedUniversity> universities;

  @override
  Widget build(BuildContext context) {
    final shown = universities.take(maxLogos).toList();
    final size = AppSizes.logoBar;
    final step = size - AppSizes.logoStackOverlap;
    final laterLogos = shown.length - 1;
    return ExcludeSemantics(
      child: SizedBox(
        width: size + step * laterLogos,
        height: size,
        child: Stack(
          children: [
            for (var i = 0; i < shown.length; i++)
              PositionedDirectional(
                start: step * i,
                child: AppLogoTile.bar(image: _image(shown[i].logoUrl)),
              ),
          ],
        ),
      ),
    );
  }

  ImageProvider? _image(String? raw) {
    final uri = CatalogueImageUrl.resolve(raw);
    return uri == null ? null : NetworkImage(uri.toString());
  }
}
