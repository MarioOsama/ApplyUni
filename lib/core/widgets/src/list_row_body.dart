import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays out an `AppListRow`'s texts and its trailing side by side, [gap]
/// apart, the trailing at the end edge (C:ListRow, Maro 2026-10-25).
///
/// The split, in order of who yields first:
/// 1. The trailing asks for its natural width (`flex: none` in the
///    export).
/// 2. It never squeezes the texts narrower than their longest word (their
///    minimum intrinsic width). That is the title's longest word, and also
///    the subtitle's when that is longer, so neither line breaks inside a
///    word because of the trailing.
/// 3. A trailing that [trailingShrinks] (the badge) yields to that floor
///    and ellipsizes. The others are never cut: a price or a note wraps
///    between its words down to its own longest word, and the icons keep
///    their size. If even that leaves the texts less than their longest
///    word, which only a very long word in a narrow row can cause, the
///    trailing keeps its floor and the title breaks inside its word.
/// 4. The trailing never takes more than the row minus [gap], so nothing
///    overflows. A single price word wider than that is the one case where
///    the price itself breaks.
///
/// The texts get exactly the rest. Both are centred vertically, as in a
/// `Row`, and the order mirrors in Arabic.
///
/// A `Row` can't do this: a non-flex child gets an unbounded width, so a
/// long badge could not ellipsize, and flex children split the space by
/// ratio and never give the unused part back. A `LayoutBuilder` could, but
/// it breaks intrinsic queries (a row under `IntrinsicHeight`); this
/// supports them.
class ListRowBody extends MultiChildRenderObjectWidget {
  /// Lays out [texts] and [trailing], [gap] apart.
  ListRowBody({
    required Widget texts,
    required Widget trailing,
    required this.gap,
    required this.trailingShrinks,
    super.key,
  }) : super(children: [texts, trailing]);

  /// The space between the texts and the trailing.
  final double gap;

  /// Whether the trailing can ellipsize, so it yields to the texts' floor.
  final bool trailingShrinks;

  @override
  RenderListRowBody createRenderObject(BuildContext context) =>
      RenderListRowBody(
        gap: gap,
        trailingShrinks: trailingShrinks,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderListRowBody renderObject,
  ) {
    renderObject
      ..gap = gap
      ..trailingShrinks = trailingShrinks
      ..textDirection = Directionality.of(context);
  }
}

/// The parent data of a [RenderListRowBody] child: only its offset.
class ListRowBodyParentData extends ContainerBoxParentData<RenderBox> {}

/// The split of one layout pass: the constraints each child gets and the
/// size it took.
typedef _Split = ({
  BoxConstraints texts,
  Size textsSize,
  BoxConstraints trailing,
  Size trailingSize,
  Size size,
});

/// The render object of [ListRowBody]: see there for the rule.
class RenderListRowBody extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, ListRowBodyParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, ListRowBodyParentData> {
  /// Creates the render object; the texts and trailing are added as
  /// children.
  RenderListRowBody({
    required double gap,
    required bool trailingShrinks,
    required TextDirection textDirection,
  }) : _gap = gap,
       _trailingShrinks = trailingShrinks,
       _textDirection = textDirection;

  /// See [ListRowBody.gap].
  double get gap => _gap;
  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  /// See [ListRowBody.trailingShrinks].
  bool get trailingShrinks => _trailingShrinks;
  bool _trailingShrinks;
  set trailingShrinks(bool value) {
    if (_trailingShrinks == value) return;
    _trailingShrinks = value;
    markNeedsLayout();
  }

  /// Which edge the trailing sits at: the right in English, the left in
  /// Arabic.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  // The widget always passes exactly two children, so both are non-null
  // whenever layout or an intrinsic query runs.
  RenderBox get _texts => firstChild!;
  RenderBox get _trailing => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ListRowBodyParentData) {
      child.parentData = ListRowBodyParentData();
    }
  }

  /// The widest the trailing may be in a row [width] wide (see
  /// [ListRowBody] for the rule).
  double _trailingMaxWidth(double width) {
    const unbounded = double.infinity;
    final natural = _trailing.getMaxIntrinsicWidth(unbounded);
    final floor = trailingShrinks
        ? 0.0
        : _trailing.getMinIntrinsicWidth(unbounded);
    final beside = width - gap - _texts.getMinIntrinsicWidth(unbounded);
    final room = math.max(0, width - gap).toDouble();
    return math.min(math.min(natural, math.max(beside, floor)), room);
  }

  /// The constraints the trailing gets in a row [width] wide.
  BoxConstraints _trailingConstraints(double width, double maxHeight) =>
      BoxConstraints(maxWidth: _trailingMaxWidth(width), maxHeight: maxHeight);

  /// The texts' width once the trailing took [trailingWidth]: the rest of
  /// the row, or their natural width when the row is unbounded.
  double _textsWidth(double width, double trailingWidth) => width.isFinite
      ? math.max(0, width - gap - trailingWidth).toDouble()
      : _texts.getMaxIntrinsicWidth(double.infinity);

  _Split _split(BoxConstraints constraints, ChildLayouter layoutChild) {
    final width = constraints.maxWidth;
    final trailing = _trailingConstraints(width, constraints.maxHeight);
    final trailingSize = layoutChild(_trailing, trailing);
    final textsWidth = _textsWidth(width, trailingSize.width);
    final texts = BoxConstraints(
      minWidth: textsWidth,
      maxWidth: textsWidth,
      maxHeight: constraints.maxHeight,
    );
    final textsSize = layoutChild(_texts, texts);
    final size = constraints.constrain(
      Size(
        textsSize.width + gap + trailingSize.width,
        math.max(textsSize.height, trailingSize.height),
      ),
    );
    return (
      texts: texts,
      textsSize: textsSize,
      trailing: trailing,
      trailingSize: trailingSize,
      size: size,
    );
  }

  /// Where a child of [childSize] sits in a body of [size]: centred
  /// vertically, at the start or the end.
  Offset _offset(Size size, Size childSize, {required bool end}) {
    final atRight = end == (textDirection == TextDirection.ltr);
    final x = atRight ? size.width - childSize.width : 0.0;
    return Offset(x, (size.height - childSize.height) / 2);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _texts.getMinIntrinsicWidth(height) +
      gap +
      (trailingShrinks ? 0 : _trailing.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _texts.getMaxIntrinsicWidth(height) +
      gap +
      _trailing.getMaxIntrinsicWidth(height);

  /// The height at [width]: the taller child, each at the width the split
  /// gives it. The trailing's actual width comes from a dry layout, since a
  /// badge or a wrapped price can end up narrower than its cap.
  double _intrinsicHeight(
    double width,
    double Function(RenderBox child, double width) childHeight,
  ) {
    final trailing = _trailingConstraints(width, double.infinity);
    final trailingWidth = _trailing.getDryLayout(trailing).width;
    return math.max(
      childHeight(_texts, _textsWidth(width, trailingWidth)),
      childHeight(_trailing, trailingWidth),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (child, w) => child.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _split(constraints, ChildLayoutHelper.dryLayoutChild).size;

  // The body's baseline is the title's first line, whatever the trailing
  // is: it is what the row reads as, and icons in the trailing can't answer
  // a dry baseline query (Flutter's Center doesn't implement it).
  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final split = _split(constraints, ChildLayoutHelper.dryLayoutChild);
    final texts = _texts.getDryBaseline(split.texts, baseline);
    return (BaselineOffset(texts) +
            _offset(split.size, split.textsSize, end: false).dy)
        .offset;
  }

  @override
  void performLayout() {
    assert(
      constraints.hasBoundedWidth,
      'An AppListRow needs a bounded width, as a ListTile does.',
    );
    final split = _split(constraints, ChildLayoutHelper.layoutChild);
    size = split.size;
    // setupParentData gave every child a ListRowBodyParentData.
    (_texts.parentData! as ListRowBodyParentData).offset = _offset(
      size,
      split.textsSize,
      end: false,
    );
    (_trailing.parentData! as ListRowBodyParentData).offset = _offset(
      size,
      split.trailingSize,
      end: true,
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    // See computeDryBaseline: the title's first line.
    final texts = _texts;
    final offset = (texts.parentData! as ListRowBodyParentData).offset;
    return (BaselineOffset(texts.getDistanceToActualBaseline(baseline)) +
            offset.dy)
        .offset;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
