import 'package:apply_uni_app/app/dev/gallery/gallery_state.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Shows [child] in the gallery's own language and text scale, whatever
/// the app's (US4 #2).
///
/// `Localizations.override` brings the locale's `Directionality` and
/// localized strings; the theme is rebuilt for that locale so the Arabic
/// type set (Cairo, +0.15) applies; the text scaler is applied last.
class GalleryFrame extends StatelessWidget {
  /// Creates a frame for [state] around [child].
  const GalleryFrame({required this.state, required this.child, super.key});

  /// The language and text scale to show [child] in.
  final GalleryState state;

  /// The gallery content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Localizations.override(
      context: context,
      locale: state.locale,
      child: Theme(
        data: AppTheme.light(state.locale),
        // Builder: MediaQuery.of must read the context below the override.
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(state.textScale)),
            child: child,
          ),
        ),
      ),
    );
  }
}
