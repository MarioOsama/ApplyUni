import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays out the modal nav bar's row: the leading control at the start,
/// the title centred on the bar, the trailing action at the end (S:NavBar
/// `isModal`, Maro 2026-10-26).
///
/// The two sides get slots of the same width, so the title between them is
/// centred on the bar whatever the trailing action's length. The slot
/// width, in order of who yields first:
/// 1. It is at least the leading control's width (its 48 hit area), which
///    never shrinks.
/// 2. It grows to the trailing action's natural width.
/// 3. It never squeezes the title below its longest word: the slot is at
///    most half of what that floor leaves. Past that the action
///    ellipsizes. This is the rule Maro set for list rows (`ListRowBody`),
///    with no ratio constant.
///
/// The floor is measured from [titleSpan] rather than asked of the title
/// child: a one-line, ellipsized `Text` reports its whole line as its
/// minimum intrinsic width, which would let any title starve the action.
///
/// The title gets exactly the rest. All three are centred vertically, and
/// the order mirrors in Arabic.
///
/// A `Row` can't make the sides equal, and a `LayoutBuilder` would break
/// intrinsic queries (a bar under `IntrinsicHeight`); this supports them.
class ModalBarLayout extends MultiChildRenderObjectWidget {
  /// Lays out `leading`, `title` and `trailing`. Pass an empty box as
  /// `trailing` when there is no action.
  ///
  /// [titleSpan] is the title's text and style, as `title` draws it.
  ModalBarLayout({
    required Widget leading,
    required Widget title,
    required Widget trailing,
    required this.titleSpan,
    super.key,
  }) : super(children: [leading, title, trailing]);

  /// The title's text and style, measured for its longest word.
  final InlineSpan titleSpan;

  @override
  RenderModalBarLayout createRenderObject(BuildContext context) =>
      RenderModalBarLayout(
        textDirection: Directionality.of(context),
        titleSpan: titleSpan,
        textScaler: MediaQuery.textScalerOf(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderModalBarLayout renderObject,
  ) {
    renderObject
      ..textDirection = Directionality.of(context)
      ..titleSpan = titleSpan
      ..textScaler = MediaQuery.textScalerOf(context);
  }
}

/// The parent data of a [RenderModalBarLayout] child: only its offset.
class ModalBarLayoutParentData extends ContainerBoxParentData<RenderBox> {}

/// One layout pass: the slot width and each child's size.
typedef _Split = ({
  double slot,
  Size leading,
  Size title,
  Size trailing,
  Size size,
});

/// The render object of [ModalBarLayout]: see there for the rule.
class RenderModalBarLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, ModalBarLayoutParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, ModalBarLayoutParentData> {
  /// Creates the render object; the three parts are added as children.
  RenderModalBarLayout({
    required TextDirection textDirection,
    required InlineSpan titleSpan,
    required TextScaler textScaler,
  }) : _textDirection = textDirection,
       _floorPainter = TextPainter(
         text: titleSpan,
         textDirection: textDirection,
         textScaler: textScaler,
       );

  // Measures the title with no line limit, so its minimum intrinsic width
  // is its longest word.
  final TextPainter _floorPainter;
  bool _floorStale = true;

  /// Which edge is the start: the left in English, the right in Arabic.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _floorPainter.textDirection = value;
    _markFloorStale();
  }

  /// See [ModalBarLayout.titleSpan].
  InlineSpan get titleSpan => _floorPainter.text!;
  set titleSpan(InlineSpan value) {
    if (_floorPainter.text == value) return;
    _floorPainter.text = value;
    _markFloorStale();
  }

  /// The text scale the title is drawn at.
  TextScaler get textScaler => _floorPainter.textScaler;
  set textScaler(TextScaler value) {
    if (_floorPainter.textScaler == value) return;
    _floorPainter.textScaler = value;
    _markFloorStale();
  }

  void _markFloorStale() {
    _floorStale = true;
    markNeedsLayout();
  }

  /// The title's longest word: the floor the slots never squeeze it under.
  double get _titleFloor {
    if (_floorStale) {
      _floorPainter.layout();
      _floorStale = false;
    }
    return _floorPainter.minIntrinsicWidth;
  }

  @override
  void dispose() {
    _floorPainter.dispose();
    super.dispose();
  }

  // The widget always passes exactly three children, so all are non-null
  // whenever layout or an intrinsic query runs.
  RenderBox get _leading => firstChild!;
  RenderBox get _title => childAfter(_leading)!;
  RenderBox get _trailing => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ModalBarLayoutParentData) {
      child.parentData = ModalBarLayoutParentData();
    }
  }

  /// The width of each side slot in a bar [width] wide (see
  /// [ModalBarLayout] for the rule).
  double _slot(double width) {
    const unbounded = double.infinity;
    final floor = _leading.getMaxIntrinsicWidth(unbounded);
    final natural = math.max(
      floor,
      _trailing.getMaxIntrinsicWidth(unbounded),
    );
    if (!width.isFinite) return natural;
    final beside = (width - _titleFloor) / 2;
    return math.max(floor, math.min(natural, beside));
  }

  /// The title's width once both slots are [slot] wide: the rest of the
  /// bar, or its natural width when the bar is unbounded.
  double _titleWidth(double width, double slot) => width.isFinite
      ? math.max(0, width - 2 * slot).toDouble()
      : _title.getMaxIntrinsicWidth(double.infinity);

  _Split _split(BoxConstraints constraints, ChildLayouter layoutChild) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final slot = _slot(width);
    final leading = layoutChild(
      _leading,
      BoxConstraints(maxWidth: slot, maxHeight: height),
    );
    final trailing = layoutChild(
      _trailing,
      BoxConstraints(maxWidth: slot, maxHeight: height),
    );
    final titleWidth = _titleWidth(width, slot);
    final title = layoutChild(
      _title,
      BoxConstraints.tightFor(width: titleWidth).copyWith(maxHeight: height),
    );
    final size = constraints.constrain(
      Size(
        2 * slot + title.width,
        math.max(title.height, math.max(leading.height, trailing.height)),
      ),
    );
    return (
      slot: slot,
      leading: leading,
      title: title,
      trailing: trailing,
      size: size,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      2 * _leading.getMaxIntrinsicWidth(height) + _titleFloor;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      2 *
          math.max(
            _leading.getMaxIntrinsicWidth(height),
            _trailing.getMaxIntrinsicWidth(height),
          ) +
      _title.getMaxIntrinsicWidth(height);

  /// The height at [width]: the tallest part, each at the width the split
  /// gives it.
  double _intrinsicHeight(
    double width,
    double Function(RenderBox child, double width) childHeight,
  ) {
    final slot = _slot(width);
    return math.max(
      childHeight(_title, _titleWidth(width, slot)),
      math.max(childHeight(_leading, slot), childHeight(_trailing, slot)),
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

  @override
  void performLayout() {
    final split = _split(constraints, ChildLayoutHelper.layoutChild);
    size = split.size;
    final ltr = textDirection == TextDirection.ltr;
    double centreY(Size child) => (size.height - child.height) / 2;
    // Leading hugs the start edge, trailing the end edge, and the title
    // fills the space between the two equal slots.
    final leadingX = ltr ? 0.0 : size.width - split.leading.width;
    final trailingX = ltr ? size.width - split.trailing.width : 0.0;
    // setupParentData gave every child a ModalBarLayoutParentData.
    (_leading.parentData! as ModalBarLayoutParentData).offset = Offset(
      leadingX,
      centreY(split.leading),
    );
    (_title.parentData! as ModalBarLayoutParentData).offset = Offset(
      split.slot,
      centreY(split.title),
    );
    (_trailing.parentData! as ModalBarLayoutParentData).offset = Offset(
      trailingX,
      centreY(split.trailing),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
