import 'package:flutter/painting.dart';

/// Colour tokens from the ApplyUni Brand Book v2.0, §12 (core palette).
///
/// The plumage colours are journey visuals, not UI colours, and Rose
/// (`#FF6B96`) is for gradients only, so neither is a token here.
abstract final class AppColors {
  /// Raspberry: the brand colour for primary actions and highlights.
  static const Color primary = Color(0xFFDF416A);

  /// Raspberry Deep: for small text and controls on light backgrounds,
  /// where [primary] does not reach the required contrast.
  static const Color primaryAccessible = Color(0xFFB82F53);

  /// Navy: brand dark for headers, splash and secondary emphasis.
  static const Color navy = Color(0xFF182841);

  /// Ink: the default text colour.
  static const Color ink = Color(0xFF110C2D);

  /// Body grey for secondary text. Use only on pure [white]; on tinted
  /// backgrounds it falls below the required contrast.
  static const Color body = Color(0xFF737477);

  /// Ghost: the page background.
  static const Color surface = Color(0xFFF9F8FF);

  /// Blush: a light raspberry tint for highlighted areas.
  static const Color tint = Color(0xFFFFF5F8);

  /// Pure white, for cards and text on dark or brand colours.
  static const Color white = Color(0xFFFFFFFF);
}
