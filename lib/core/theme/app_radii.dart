import 'package:flutter/painting.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Corner radius tokens, scaled to the 402 x 874 design frame.
///
/// These are placeholders until the design system lands in spec 002. They
/// are getters because ScreenUtil is only initialised at runtime, so read
/// them inside the `ScreenUtilInit` subtree.
abstract final class AppRadii {
  /// Small radius: 8 at the design size.
  static Radius get sm => Radius.circular(8.r);

  /// Medium radius: 12 at the design size.
  static Radius get md => Radius.circular(12.r);

  /// Large radius: 20 at the design size.
  static Radius get lg => Radius.circular(20.r);

  /// [sm] on every corner.
  static BorderRadius get smBorder => BorderRadius.all(sm);

  /// [md] on every corner.
  static BorderRadius get mdBorder => BorderRadius.all(md);

  /// [lg] on every corner.
  static BorderRadius get lgBorder => BorderRadius.all(lg);
}
