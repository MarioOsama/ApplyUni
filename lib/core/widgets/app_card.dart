import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// A white card with a Line hairline border: the container the exports put
/// lists, summaries and grouped content in (C:Components, data-model §7).
///
/// Like the export's block element, it fills the width its parent allows
/// (its content width when that width is unbounded). It does not clip
/// [child]: content that reaches the edges, such as list rows, shapes
/// itself to the corners, which keeps the focus rings of controls inside
/// it whole.
///
/// With [onTap] the whole card is one tappable item and gets the derived
/// pressed overlay and a focus ring outside its border, where a card has
/// room for one. Without it the card is plain content: not dimmed, not
/// announced as disabled (contract rule 3 covers controls only).
class AppCard extends StatelessWidget {
  /// Creates a card around [child].
  ///
  /// [padding] defaults to `AppSpacing.cardPadding` on every side, inside
  /// the border; pass `EdgeInsetsDirectional.zero` for content that runs to
  /// the edges. [large] picks the larger corner radius of the full
  /// university card and the tracker.
  const AppCard({
    required this.child,
    this.padding,
    this.large = false,
    this.onTap,
    super.key,
  });

  /// The card's content.
  final Widget child;

  /// The space between the border and [child], or null for the default.
  final EdgeInsetsGeometry? padding;

  /// Whether the card uses `AppRadii.cardLarge` (18) instead of
  /// `AppRadii.card` (16).
  final bool large;

  /// Called when the card is tapped, or null for a card that isn't
  /// tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = large ? AppRadii.cardLargeBorder : AppRadii.cardBorder;
    final card = FillWidth(
      // A Container, not a DecoratedBox, so the padding starts inside the
      // border as in the export's CSS box.
      child: Container(
        padding: padding ?? EdgeInsetsDirectional.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
          borderRadius: radius,
        ),
        child: child,
      ),
    );

    final onTap = this.onTap;
    if (onTap == null) return card;
    return InteractiveSurface(
      shape: RoundedRectangleBorder(borderRadius: radius),
      onTap: onTap,
      // A card opens a page; it is not announced as a button.
      button: false,
      child: card,
    );
  }
}
