import 'package:flutter/widgets.dart';

/// Lays [child] out at least as tall as the space it is given, so a
/// `Spacer` in it pushes the last item to the bottom of the screen (A.5's
/// "Continue as guest"), and scrolls when it is taller: at a large text
/// scale, or above the keyboard.
///
/// For a page whose scaffold doesn't scroll (`scrollable: false`).
class AuthFillScroll extends StatelessWidget {
  /// Creates the layout, with [padding] inside the scrolling area.
  const AuthFillScroll({required this.padding, required this.child, super.key});

  /// Space around [child], inside the scrolling area.
  final EdgeInsetsGeometry padding;

  /// The content, usually a `Column` with a `Spacer`.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          // The column's natural height, so the Spacer has room only when
          // the content is shorter than the screen.
          child: IntrinsicHeight(
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
