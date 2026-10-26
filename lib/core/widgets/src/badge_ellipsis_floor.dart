import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// What `TextOverflow.ellipsis` draws at the cut.
const String _ellipsis = '…';

/// Wraps a badge's one-line, ellipsized label [child] so the badge never
/// narrows past one "…" and always shows something (Maro 2026-10-26).
///
/// - Its minimum intrinsic width is one "…" in [style], not the label's
///   longest word. `ListRowBody` never squeezes a trailing below that, so
///   with the badge's padding added on the way up, the badge keeps its
///   padding plus an ellipsis instead of shrinking to a blank sliver.
/// - At that width Flutter's paragraph draws nothing: it only draws the
///   "…" once the label's first glyph fits beside it. So when the label
///   would draw nothing, this paints the "…" itself, at the start edge.
///   Semantics still come from the child, so the full label is read.
///
/// Both are measured with `TextPainter`s, as `ModalBarLayout` measures its
/// title floor, in the style, text scale, direction and locale the label's
/// `Text` draws with.
class BadgeEllipsisFloor extends SingleChildRenderObjectWidget {
  /// Wraps [child], a `Text` showing [label] in [style] on one line.
  const BadgeEllipsisFloor({
    required this.label,
    required this.style,
    required super.child,
    this.textDirection,
    super.key,
  });

  /// The direction [child] lays the label out in, when it is not the ambient
  /// one (a `ContentText` follows its content), so the "…" is painted on the
  /// side the label would end on. Null for the ambient direction.
  final TextDirection? textDirection;

  /// The label [child] draws.
  final String label;

  /// The label's style, before the `Text` merges in the default one.
  final TextStyle style;

  /// [style] as the label's `Text` draws it: merged into the ambient
  /// default style, and bold when the platform asks for bold text.
  TextStyle _effectiveStyle(BuildContext context) {
    final effective = DefaultTextStyle.of(context).style.merge(style);
    if (!MediaQuery.boldTextOf(context)) return effective;
    return effective.merge(const TextStyle(fontWeight: FontWeight.bold));
  }

  @override
  RenderBadgeEllipsisFloor createRenderObject(BuildContext context) =>
      RenderBadgeEllipsisFloor(
        label: label,
        style: _effectiveStyle(context),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: textDirection ?? Directionality.of(context),
        locale: Localizations.maybeLocaleOf(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderBadgeEllipsisFloor renderObject,
  ) {
    renderObject
      ..setText(label: label, style: _effectiveStyle(context))
      ..textScaler = MediaQuery.textScalerOf(context)
      ..textDirection = textDirection ?? Directionality.of(context)
      ..locale = Localizations.maybeLocaleOf(context);
  }
}

/// The render object of [BadgeEllipsisFloor]: its child's box, with the
/// "…" as its minimum intrinsic width, and painted when the child would
/// draw nothing.
class RenderBadgeEllipsisFloor extends RenderProxyBox {
  /// Creates the render object for [label] drawn in [style].
  RenderBadgeEllipsisFloor({
    required String label,
    required TextStyle style,
    required TextScaler textScaler,
    required TextDirection textDirection,
    required Locale? locale,
  }) : _ellipsisPainter = TextPainter(
         text: TextSpan(text: _ellipsis, style: style),
         textScaler: textScaler,
         textDirection: textDirection,
         locale: locale,
       ),
       // A mirror of the child's paragraph, to learn whether it draws
       // anything at the width it gets.
       _labelPainter = TextPainter(
         text: TextSpan(text: label, style: style),
         textScaler: textScaler,
         textDirection: textDirection,
         locale: locale,
         maxLines: 1,
         ellipsis: _ellipsis,
       );

  final TextPainter _ellipsisPainter;
  final TextPainter _labelPainter;
  bool _ellipsisStale = true;
  bool _drawsNothing = false;

  /// The label and the style it is drawn in.
  void setText({required String label, required TextStyle style}) {
    final ellipsis = TextSpan(text: _ellipsis, style: style);
    final text = TextSpan(text: label, style: style);
    if (_ellipsisPainter.text == ellipsis && _labelPainter.text == text) {
      return;
    }
    _ellipsisPainter.text = ellipsis;
    _labelPainter.text = text;
    _markStale();
  }

  /// The text scale the label is drawn at.
  TextScaler get textScaler => _ellipsisPainter.textScaler;
  set textScaler(TextScaler value) {
    if (_ellipsisPainter.textScaler == value) return;
    _ellipsisPainter.textScaler = value;
    _labelPainter.textScaler = value;
    _markStale();
  }

  /// The label's direction, which also sets the start edge for the "…".
  // Always set: the constructor requires it.
  TextDirection get textDirection => _ellipsisPainter.textDirection!;
  set textDirection(TextDirection value) {
    if (_ellipsisPainter.textDirection == value) return;
    _ellipsisPainter.textDirection = value;
    _labelPainter.textDirection = value;
    _markStale();
  }

  /// The label's locale, which picks its glyphs.
  Locale? get locale => _ellipsisPainter.locale;
  set locale(Locale? value) {
    if (_ellipsisPainter.locale == value) return;
    _ellipsisPainter.locale = value;
    _labelPainter.locale = value;
    _markStale();
  }

  // A layout, not just a repaint: it also clears the intrinsic widths
  // cached up the tree, which ListRowBody reads.
  void _markStale() {
    _ellipsisStale = true;
    markNeedsLayout();
  }

  double get _ellipsisWidth {
    if (_ellipsisStale) {
      _ellipsisPainter.layout();
      _ellipsisStale = false;
    }
    return _ellipsisPainter.maxIntrinsicWidth;
  }

  // A label narrower than the "…" never ellipsizes, so its own width is
  // the floor then (an empty label has none).
  @override
  double computeMinIntrinsicWidth(double height) {
    final child = this.child;
    if (child == null) return 0;
    return math.min(_ellipsisWidth, child.getMaxIntrinsicWidth(height));
  }

  @override
  void performLayout() {
    super.performLayout();
    final text = _labelPainter.plainText;
    if (text.isEmpty || !constraints.hasBoundedWidth) {
      _drawsNothing = false;
      return;
    }
    // The child's paragraph lays out at the same maximum width.
    _labelPainter.layout(maxWidth: constraints.maxWidth);
    _drawsNothing = _labelPainter
        .getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: text.length),
        )
        .isEmpty;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_drawsNothing) {
      super.paint(context, offset);
      return;
    }
    final painter = _ellipsisPainter;
    // Laid out by now: the floor was read before this box got its width.
    final width = _ellipsisWidth;
    final x = textDirection == TextDirection.rtl ? size.width - width : 0.0;
    painter.paint(
      context.canvas,
      offset + Offset(x, (size.height - painter.height) / 2),
    );
  }

  @override
  void dispose() {
    _ellipsisPainter.dispose();
    _labelPainter.dispose();
    super.dispose();
  }
}
