import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_provider_brand.dart';
import 'package:apply_uni_app/core/utils/svg_path_data.dart';
import 'package:flutter/widgets.dart';

// The logos' path data, copied unchanged from the SVGs in
// `docs/design/auth/Auth Social.dc.html` (spec 009, A.1/A.3/A.5), with each
// SVG's viewBox side. No SVG package is in the app, so they are drawn here.
const double _googleViewBox = 48;
const String _googleRed =
    'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 '
    '0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 '
    '9.5z';
const String _googleBlue =
    'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 '
    '2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z';
const String _googleYellow =
    'M10.53 '
    '28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 '
    '16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z';
const String _googleGreen =
    'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 '
    '2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 '
    '14.62 48 24 48z';

const double _appleViewBox = 24;
const String _apple =
    'M12.152 6.896c-.948 0-2.415-1.078-3.96-1.04-2.04.027-3.91 '
    '1.183-4.961 3.014-2.117 3.675-.546 9.103 1.519 12.09 1.013 1.454 '
    '2.208 3.09 3.792 3.039 1.52-.065 2.09-.987 3.935-.987 1.831 0 '
    '2.35.987 3.96.948 1.637-.026 2.676-1.48 3.676-2.948 1.156-1.688 '
    '1.636-3.325 '
    '1.662-3.415-.039-.013-3.182-1.221-3.22-4.857-.026-3.04 2.48-4.494 '
    '2.597-4.559-1.429-2.09-3.623-2.324-4.39-2.376-2-.156-3.675 '
    '1.09-4.61 1.09zM15.53 3.83c.843-1.012 1.4-2.427 '
    '1.245-3.83-1.207.052-2.662.805-3.532 1.818-.78.896-1.454 '
    '2.338-1.273 3.714 1.338.104 2.715-.688 3.559-1.701';

/// The Google G or the Apple logo, drawn as vectors at [size] square, which
/// is [AppIconSizes.providerLogo] unless given (spec 009, A.1/A.3/A.5).
///
/// It carries no semantics: the button's label already names the provider.
class ProviderLogo extends StatelessWidget {
  /// Creates the logo of [provider].
  const ProviderLogo({required this.provider, this.size, super.key});

  /// Whose logo to draw.
  final SocialProvider provider;

  /// The side of the square, or null for [AppIconSizes.providerLogo].
  final double? size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size ?? AppIconSizes.providerLogo,
        child: CustomPaint(painter: _LogoPainter(provider)),
      ),
    );
  }
}

/// The paths of a logo, with the colour of each and the side of the square
/// they are drawn in.
class _LogoShape {
  const _LogoShape(this.viewBox, this.parts);

  final double viewBox;
  final List<(Path, Color)> parts;
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.provider);

  final SocialProvider provider;

  // Parsed once: the data never changes.
  static final _LogoShape _google = _LogoShape(_googleViewBox, [
    (parseSvgPathData(_googleRed), AppProviderBrand.googleRed),
    (parseSvgPathData(_googleBlue), AppProviderBrand.googleBlue),
    (parseSvgPathData(_googleYellow), AppProviderBrand.googleYellow),
    (parseSvgPathData(_googleGreen), AppProviderBrand.googleGreen),
  ]);
  static final _LogoShape _appleShape = _LogoShape(_appleViewBox, [
    (parseSvgPathData(_apple), AppProviderBrand.appleContent),
  ]);

  @override
  void paint(Canvas canvas, Size size) {
    final shape = switch (provider) {
      SocialProvider.google => _google,
      SocialProvider.apple => _appleShape,
    };
    canvas
      ..save()
      ..scale(size.width / shape.viewBox, size.height / shape.viewBox);
    for (final (path, color) in shape.parts) {
      canvas.drawPath(path, Paint()..color = color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) =>
      oldDelegate.provider != provider;
}
