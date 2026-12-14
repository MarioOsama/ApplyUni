import 'package:flutter/painting.dart';

/// The colours of the Google and Apple sign-in buttons, as each provider's
/// branding guidelines set them (spec 009, A.1/A.3/A.5, FR-002).
///
/// They are not part of the app's own palette and must not be restyled:
/// Apple's button is black with a white logo, and Google's is white with a
/// grey outline, a four-colour G and dark grey text. They live here, with the
/// other colour tokens, so no widget writes a literal.
abstract final class AppProviderBrand {
  /// Apple's black button fill (Human Interface Guidelines, black style).
  static const Color appleFill = Color(0xFF000000);

  /// The Apple logo and label on [appleFill].
  static const Color appleContent = Color(0xFFFFFFFF);

  /// Google's button fill.
  static const Color googleFill = Color(0xFFFFFFFF);

  /// Google's button outline.
  static const Color googleOutline = Color(0xFF747775);

  /// Google's button label.
  static const Color googleText = Color(0xFF1F1F1F);

  /// The red of the Google G.
  static const Color googleRed = Color(0xFFEA4335);

  /// The blue of the Google G.
  static const Color googleBlue = Color(0xFF4285F4);

  /// The yellow of the Google G.
  static const Color googleYellow = Color(0xFFFBBC05);

  /// The green of the Google G.
  static const Color googleGreen = Color(0xFF34A853);
}
