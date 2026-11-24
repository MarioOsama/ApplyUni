import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:flutter/material.dart';

/// A bare glyph that takes taps: an icon in [color] with no circle behind
/// it, such as the Raspberry heart at the end of a Saved row (F.1; spec 006
/// US7 #2).
///
/// It takes taps across [AppSizes.minTapTarget] and is announced as one
/// button named [label]. Without [onPressed] it is dimmed to
/// [AppStateTokens.disabledOpacity] and announced as disabled. A press
/// paints the flat light overlay the other light controls use
/// ([AppStateTokens.pressedOverlayOnLight]) in a circle over the target.
///
/// `AppIconButton` draws a navy glyph on a circle; use this one where the
/// design draws the glyph alone, in its own colour. The glyph is drawn at
/// [AppIconSizes.rowLarge].
class AppBareIconButton extends StatelessWidget {
  /// Creates the button; [label] is what a screen reader announces.
  const AppBareIconButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// The glyph.
  final IconData icon;

  /// The glyph's colour while enabled; a disabled button draws it at
  /// [AppStateTokens.disabledOpacity].
  final Color color;

  /// What the button does, for screen readers.
  final String label;

  /// Called on tap, or null to disable the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      // Its own Material, so the pressed overlay paints above a card's
      // white instead of under it.
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(
            AppStateTokens.pressedOverlayOnLight,
          ),
          child: SizedBox.square(
            dimension: AppSizes.minTapTarget,
            child: Center(
              child: Icon(
                icon,
                size: AppIconSizes.rowLarge,
                color: enabled
                    ? color
                    : color.withValues(alpha: AppStateTokens.disabledOpacity),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
