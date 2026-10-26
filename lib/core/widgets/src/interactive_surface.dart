import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:flutter/material.dart';

/// The tappable base of every design-system control: buttons, chips, rows,
/// cards, tiles and tabs.
///
/// The design draws resting states only, so the derived states (research
/// R13) live here once instead of in each component:
/// - **Pressed**: an overlay clipped to [shape] while the pointer is down,
///   [AppStateTokens.pressedOverlayOnFilled] on [filled] controls and
///   [AppStateTokens.pressedOverlayOnLight] on the rest. There is no ripple:
///   the design shows none.
/// - **Focused**: a navy [AppStateTokens.focusRingWidth] ring,
///   [AppStateTokens.focusRingGap] outside [shape], only when focus came
///   from a keyboard or switch access. A touch never shows it. With
///   [insetFocusRing] the ring is drawn inside the box instead.
/// - **Disabled** (no [onTap]): the whole control at
///   [AppStateTokens.disabledOpacity], unfocusable, and announced as
///   disabled.
///
/// The hit area is at least [AppSizes.minTapTarget] on both axes (FR-041),
/// while [child] keeps its own size, centred: a 44 floating button still
/// looks 44 but takes taps across 48. The surface passes its incoming
/// constraints to [child] unchanged, so a full-width button still
/// stretches.
///
/// [ForcedInteractionState] can force pressed and focused, for the gallery
/// and tests.
class InteractiveSurface extends StatefulWidget {
  /// Creates an interactive surface around [child].
  ///
  /// [shape] is the outline of the visual [child]; the overlay and the
  /// focus ring follow it. [shape]'s own border side is ignored: [child]
  /// paints its border, and painting it again would double it.
  const InteractiveSurface({
    required this.child,
    required this.shape,
    this.onTap,
    this.filled = false,
    this.semanticLabel,
    this.button = true,
    this.selected,
    this.insetFocusRing = false,
    super.key,
  });

  /// The visual control. It sizes itself; the surface only grows the hit
  /// area around it.
  final Widget child;

  /// Called on tap and on keyboard activation (Enter, Space). Null disables
  /// the surface.
  final VoidCallback? onTap;

  /// The outline the pressed overlay is clipped to and the focus ring
  /// follows.
  final OutlinedBorder shape;

  /// Whether [child] is a filled control (the primary gradient, navy). It
  /// picks the white pressed overlay, since a navy one would muddy the
  /// brand colour.
  final bool filled;

  /// The screen-reader label. Required for icon-only controls, which have
  /// no text for screen readers to read; text in [child] is read after it.
  final String? semanticLabel;

  /// Whether screen readers announce the surface as a button. Rows and
  /// cards that open a page set it to false.
  final bool button;

  /// The selected state announced to screen readers (chips, tabs), or null
  /// when the control has no selected state.
  final bool? selected;

  /// Whether the focus ring is drawn inside the box rather than outside
  /// it.
  ///
  /// For full-width controls stacked edge to edge (list rows,
  /// notification rows): an outside ring would fall off the screen at the
  /// sides and under the next row. The inset ring is the outside one
  /// mirrored: [AppStateTokens.focusRingGap] in from the edge, the stroke
  /// inward from there, corners shrunk by the gap to stay parallel. So the
  /// whole stroke lies inside the box, and the gap keeps it clear of a
  /// divider or a card's hairline at the edge, as the outside ring's gap
  /// keeps it clear of the control's own border.
  final bool insetFocusRing;

  @override
  State<InteractiveSurface> createState() => _InteractiveSurfaceState();
}

class _InteractiveSurfaceState extends State<InteractiveSurface> {
  bool _pointerDown = false;
  bool _focusHighlighted = false;

  bool get _enabled => widget.onTap != null;

  @override
  void didUpdateWidget(InteractiveSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Disabled mid-press: no tap-up will clear the overlay.
    if (!_enabled) _pointerDown = false;
  }

  void _setPointerDown(bool value) {
    if (_pointerDown != value) setState(() => _pointerDown = value);
  }

  void _setFocusHighlighted(bool value) {
    if (_focusHighlighted != value) setState(() => _focusHighlighted = value);
  }

  void _activate() => widget.onTap?.call();

  @override
  Widget build(BuildContext context) {
    final forced = ForcedInteractionState.of(context);
    final enabled = _enabled;
    final pressed =
        enabled && (_pointerDown || forced.contains(WidgetState.pressed));
    final focused =
        enabled && (_focusHighlighted || forced.contains(WidgetState.focused));
    final overlay = widget.filled
        ? AppStateTokens.pressedOverlayOnFilled
        : AppStateTokens.pressedOverlayOnLight;
    final ringGap = AppStateTokens.focusRingGap;
    // Outside: the ring box grows by the gap. Inset: it shrinks by it.
    final ringOffset = widget.insetFocusRing ? ringGap : -ringGap;

    final visual = Stack(
      clipBehavior: Clip.none,
      // Like the hit-area stack below: [child] gets the constraints as-is.
      fit: StackFit.passthrough,
      children: [
        // Always present, so toggling pressed never rebuilds [child]'s
        // subtree from scratch.
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            color: pressed ? overlay : null,
            shape: widget.shape.copyWith(side: BorderSide.none),
          ),
          child: widget.child,
        ),
        if (focused)
          PositionedDirectional(
            start: ringOffset,
            end: ringOffset,
            top: ringOffset,
            bottom: ringOffset,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: widget.insetFocusRing
                      ? _insetRingShape(ringGap, Directionality.of(context))
                      : _ringShape(ringGap),
                ),
              ),
            ),
          ),
      ],
    );

    return Semantics(
      container: true,
      button: widget.button,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      onTap: widget.onTap,
      child: ExcludeFocus(
        excluding: !enabled,
        child: FocusableActionDetector(
          enabled: enabled,
          mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          // Called only for keyboard / switch-access focus
          // (FocusHighlightMode.traditional), never for touch.
          onShowFocusHighlight: _setFocusHighlighted,
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _activate(),
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) => _activate(),
            ),
          },
          child: GestureDetector(
            // Opaque, so the padding around a small visual takes taps too.
            behavior: HitTestBehavior.opaque,
            // The Semantics above already carries the tap action.
            excludeFromSemantics: true,
            onTap: widget.onTap,
            onTapDown: enabled ? (_) => _setPointerDown(true) : null,
            onTapUp: enabled ? (_) => _setPointerDown(false) : null,
            onTapCancel: enabled ? () => _setPointerDown(false) : null,
            child: Opacity(
              opacity: enabled ? 1 : AppStateTokens.disabledOpacity,
              child: Stack(
                alignment: Alignment.center,
                // Passthrough hands [child] the incoming constraints as they
                // are, so tight (full-width) constraints still stretch it.
                fit: StackFit.passthrough,
                children: [
                  // A childless box takes the smallest size its constraints
                  // allow, so it raises the surface to the tap floor and no
                  // further.
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.minTapTarget,
                      minHeight: AppSizes.minTapTarget,
                    ),
                  ),
                  visual,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The ring's outline: [InteractiveSurface.shape] drawn [gap] further out
  /// with a navy side. Rounded corners grow by [gap] so the ring stays
  /// parallel to the control's edge.
  OutlinedBorder _ringShape(double gap) {
    final side = BorderSide(
      color: AppColors.navy,
      width: AppStateTokens.focusRingWidth,
      strokeAlign: BorderSide.strokeAlignOutside,
    );
    final shape = widget.shape;
    if (shape is RoundedRectangleBorder) {
      return shape.copyWith(
        side: side,
        borderRadius: shape.borderRadius.add(BorderRadius.circular(gap)),
      );
    }
    return shape.copyWith(side: side);
  }

  /// The inset ring's outline: [InteractiveSurface.shape] drawn [gap]
  /// further in, with the stroke inside it, so none of it leaves the box.
  /// Rounded corners shrink by [gap], never below square, so the ring stays
  /// parallel to the control's edge.
  OutlinedBorder _insetRingShape(double gap, TextDirection direction) {
    // BorderSide's default alignment is inside.
    final side = BorderSide(
      color: AppColors.navy,
      width: AppStateTokens.focusRingWidth,
    );
    final shape = widget.shape;
    if (shape is RoundedRectangleBorder) {
      final radius = shape.borderRadius.resolve(direction);
      final shrink = Radius.circular(gap);
      Radius inset(Radius corner) =>
          (corner - shrink).clamp(minimum: Radius.zero);
      return shape.copyWith(
        side: side,
        borderRadius: BorderRadius.only(
          topLeft: inset(radius.topLeft),
          topRight: inset(radius.topRight),
          bottomLeft: inset(radius.bottomLeft),
          bottomRight: inset(radius.bottomRight),
        ),
      );
    }
    return shape.copyWith(side: side);
  }
}
