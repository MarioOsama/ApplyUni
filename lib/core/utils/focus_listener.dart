import 'package:flutter/widgets.dart';

/// Tells a form field losing focus apart from the other notices its node
/// sends.
extension FocusListener on FocusNode {
  /// Calls [onFocused] when the node notifies while it has focus, and
  /// [onLeft] when it loses the focus it had.
  ///
  /// A node also notifies when its properties change: a `TextField` that is
  /// disabled while a request or a provider sign-in runs, or enabled again,
  /// notifies without having had focus. The student has not left it then, so
  /// its message must not show.
  void addFocusListener({
    required VoidCallback onLeft,
    VoidCallback? onFocused,
  }) {
    var hadFocus = hasFocus;
    addListener(() {
      final left = hadFocus && !hasFocus;
      hadFocus = hasFocus;
      if (hasFocus) {
        onFocused?.call();
      } else if (left) {
        onLeft();
      }
    });
  }
}
