import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Keeps every word of its text [child] whole in a narrow width.
///
/// Flutter breaks a word wider than the line part-way through ("Programm /
/// es"). This lays the child out no narrower than its widest word (its
/// minimum intrinsic width) and, when that is wider than the width given,
/// draws it scaled down to fit. Text that fits is untouched and still wraps
/// at spaces at full size.
///
/// It answers intrinsic size queries, so it works under `IntrinsicHeight`
/// (a row of tiles kept the same height), where a `LayoutBuilder` can't.
class WordFit extends SingleChildRenderObjectWidget {
  /// Creates a [WordFit] around [child], usually a `Text`.
  const WordFit({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWordFit();
}

class _RenderWordFit extends RenderProxyBox {
  double _scale = 1;

  // How much [child] must shrink for its widest word to fit [maxWidth].
  double _scaleFor(RenderBox child, double maxWidth) {
    if (!maxWidth.isFinite || maxWidth <= 0) return 1;
    final widest = child.getMinIntrinsicWidth(double.infinity);
    return widest > maxWidth ? maxWidth / widest : 1;
  }

  BoxConstraints _inner(BoxConstraints constraints, double scale) =>
      BoxConstraints(
        minWidth: constraints.minWidth / scale,
        maxWidth: constraints.maxWidth / scale,
      );

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    _scale = _scaleFor(child, constraints.maxWidth);
    if (_scale == 1) {
      child.layout(constraints, parentUsesSize: true);
      size = child.size;
      return;
    }
    child.layout(_inner(constraints, _scale), parentUsesSize: true);
    size = constraints.constrain(child.size * _scale);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final scale = _scaleFor(child, constraints.maxWidth);
    if (scale == 1) return child.getDryLayout(constraints);
    return constraints.constrain(
      child.getDryLayout(_inner(constraints, scale)) * scale,
    );
  }

  double _height(double width, double Function(RenderBox, double) height) {
    final child = this.child;
    if (child == null) return 0;
    final scale = _scaleFor(child, width);
    return height(child, width / scale) * scale;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMaxIntrinsicHeight(w));

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || _scale == 1) {
      layer = null;
      return super.paint(context, offset);
    }
    final old = layer;
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      super.paint,
      oldLayer: old is TransformLayer ? old : null,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }
}
