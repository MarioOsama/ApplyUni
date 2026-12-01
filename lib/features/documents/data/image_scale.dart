/// How `flutter_image_compress` is asked for an exact long side (spec 007,
/// R6).
///
/// The plugin scales by `max(1, min(width / minWidth, height / minHeight))`
/// on Android and by the short side on iOS. Passing the same value for
/// `minWidth` and `minHeight` and choosing it from the short side makes the
/// long side come out at [longSide] on both, whatever the orientation.
int reducedSide(int width, int height, int longSide) {
  final long = width > height ? width : height;
  final short = width > height ? height : width;
  // Never scale an image up: it already fits, so keep its own short side
  // (the plugin then leaves the size as it is).
  if (long <= longSide) return short;
  final side = (longSide * short / long).round();
  return side < 1 ? 1 : side;
}
