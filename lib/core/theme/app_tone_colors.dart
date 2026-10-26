import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';

/// A status tone's colours: the fill and the text drawn on it.
///
/// The status badge tones (C:StatusBadge) are always used as a pair, and
/// each pair is a contrast-checked combination (research R6). Keeping them
/// together stops a component from pairing one tone's background with
/// another tone's text.
class AppToneColors extends Equatable {
  /// Creates a tone from its [background] and [foreground] colours.
  const AppToneColors({required this.background, required this.foreground});

  /// Interpolates both colours, for `ThemeExtension.lerp`.
  factory AppToneColors.lerp(AppToneColors a, AppToneColors b, double t) {
    return AppToneColors(
      background: _lerpColor(a.background, b.background, t),
      foreground: _lerpColor(a.foreground, b.foreground, t),
    );
  }

  /// The badge fill.
  final Color background;

  /// The text and icon colour on [background].
  final Color foreground;

  // Color.lerp only returns null when both ends are null, which the
  // non-null parameters rule out; the fallback just satisfies the type.
  static Color _lerpColor(Color a, Color b, double t) =>
      Color.lerp(a, b, t) ?? a;

  @override
  List<Object?> get props => [background, foreground];
}
