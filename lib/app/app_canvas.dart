import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Decides how much of the screen the app uses.
///
/// On a phone (a screen no wider than [AppSizes.maxContentWidth]) it adds
/// nothing: [builder]'s widget gets the screen and ScreenUtil keeps the
/// screen's own size. On anything wider (an iPad, a tablet) the app is laid
/// out in a centred column [AppSizes.maxContentWidth] wide and as tall as
/// the screen, and the rest of the screen shows the app's background
/// colour.
///
/// The column, not the screen, is what ScreenUtil measures there.
/// `ScreenUtilInit` reads the platform view directly and ignores any
/// `MediaQuery` above it, so the canvas hands ScreenUtil the column's
/// metrics itself, then builds the app below a `MediaQuery` with the same
/// metrics. Put it inside `ScreenUtilInit`'s builder and above
/// `MaterialApp`: dialogs, sheets, snack bars and the keyboard inset all
/// belong to the app's navigator and so stay inside the column.
class AppCanvas extends StatelessWidget {
  /// Creates the canvas around the app [builder] builds.
  ///
  /// [builder] runs after ScreenUtil has been set for the canvas, so
  /// anything it builds may read ScreenUtil's scaled values.
  const AppCanvas({required this.builder, super.key});

  /// Builds the app inside the canvas.
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context);
    if (screen.size.width <= AppSizes.maxContentWidth) {
      return builder(context);
    }

    final columnSize = Size(AppSizes.maxContentWidth, screen.size.height);
    // The screen's side insets (rounded corners, the notch in landscape)
    // fall outside a centred column, so inside it there are none; the top,
    // bottom and keyboard insets stay.
    final column = screen.copyWith(
      size: columnSize,
      padding: _withoutSides(screen.padding),
      viewPadding: _withoutSides(screen.viewPadding),
      viewInsets: _withoutSides(screen.viewInsets),
      systemGestureInsets: _withoutSides(screen.systemGestureInsets),
    );
    ScreenUtil.configure(data: column);

    return ColoredBox(
      color: AppColors.ghost,
      child: Center(
        child: SizedBox.fromSize(
          size: columnSize,
          child: MediaQuery(
            data: column,
            child: Builder(builder: builder),
          ),
        ),
      ),
    );
  }

  static EdgeInsets _withoutSides(EdgeInsets insets) =>
      insets.copyWith(left: 0, right: 0);
}
