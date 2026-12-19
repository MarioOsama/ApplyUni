import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// A tappable part of the comparison (a column header, a programme name)
/// that shows the pressed overlay above the table's white.
///
/// It owns a transparent `Material` so the overlay paints inside the cell,
/// over the row's fill, instead of under it. A screen reader reads it as
/// one button named [semanticLabel]; without one it reads its content.
class CompareTapArea extends StatelessWidget {
  /// Creates a tap area around [child].
  const CompareTapArea({
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.sortKey,
    super.key,
  });

  /// Called on tap.
  final VoidCallback onTap;

  /// What a screen reader announces instead of the content, or null to
  /// read the content.
  final String? semanticLabel;

  /// Where a screen reader reads this among its siblings, or null to leave
  /// it to their positions.
  final SemanticsSortKey? sortKey;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: semanticLabel,
      sortKey: sortKey,
      excludeSemantics: semanticLabel != null,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(
            AppStateTokens.pressedOverlayOnLight,
          ),
          child: child,
        ),
      ),
    );
  }
}
