import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Border width tokens, scaled to the 402 x 874 design frame
/// (data-model §5).
///
/// The contract lists them with the other scaled getters, and research R4
/// scales dimensions by width (`.w`), so strokes thin slightly on narrower
/// phones in step with the controls they outline. They are getters because
/// ScreenUtil is only initialised at runtime, so read them inside the
/// `ScreenUtilInit` subtree.
///
/// Sources: C:Name = `components/Name.dc.html`, S:Name =
/// `shell/Name.dc.html`.
abstract final class AppStrokes {
  /// Hairline: 1 at the design size. Card borders, dividers and input
  /// outlines. C:UniversityCard, C:TextField, S:Shell.
  static double get hairline => 1.w;

  /// Outline button border: 1.5 at the design size. C:Button (outline),
  /// S:ActionBar.
  static double get outline => 1.5.w;

  /// Focused text field border: 1.5 at the design size. C:TextField (focus).
  static double get focus => 1.5.w;

  /// Text field error border: 2 at the design size. C:TextField (error).
  static double get error => 2.w;

  /// Unchecked checkbox border: 2 at the design size. C:ListRow.
  static double get checkbox => 2.w;

  /// Ghost ring around the root nav bar's unread dot: 2 at the design
  /// size, drawn outside the dot so its fill stays `unreadDot`. S:NavBar.
  static double get dotRing => 2.w;

  /// The ring around the notification a push opened: 2 at the design size,
  /// drawn inside the row (spec 008, N.3).
  static double get highlightRing => 2.w;

  /// The caret drawn in the code box being typed: 2 at the design size
  /// (A.7, spec 004).
  static double get caret => 2.w;

  /// Dash and gap of a dashed outline: 4.5 and 2 at the design size, the
  /// pattern the C.3 export draws for "Add a programme" (CSS `dashed` at
  /// 1.5). Pairs with [outline]; read inside the `ScreenUtilInit` subtree.
  static List<double> get dashedOutline => [4.5.w, 2.w];

  /// Half of [outline]: how far a line of that width is drawn in from a
  /// box's edge so the whole stroke stays inside it.
  static double get outlineInset => outline / 2;
}
