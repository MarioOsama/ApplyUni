import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Makes [child] as wide as a bounded parent allows, and as wide as its
/// content when the width is unbounded.
///
/// The exports draw cards and tiles as block elements that fill their
/// container. `SizedBox(width: double.infinity)` does that too, but throws
/// in an unbounded width (a horizontal list, a `Row` without `Expanded`),
/// and `LayoutBuilder` throws under `IntrinsicHeight`, which callers use to
/// line up tiles of different heights. This does neither: it only tightens
/// a width that is already bounded, and reports the child's intrinsics.
class FillWidth extends SingleChildRenderObjectWidget {
  /// Creates a [FillWidth] around [child].
  const FillWidth({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillWidth();
}

class _RenderFillWidth extends RenderProxyBox {
  BoxConstraints _fill(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints.tighten(width: constraints.maxWidth)
      : constraints;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      child?.getDryLayout(_fill(constraints)) ?? constraints.smallest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_fill(constraints), parentUsesSize: true);
    size = child.size;
  }
}
