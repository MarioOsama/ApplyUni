import 'package:go_router/go_router.dart';

/// What the student is looking at, as the router sees it.
extension TopLocation on GoRouter {
  /// The location of the screen on top of the stack.
  ///
  /// `push` leaves the delegate's own `uri` at the screen below, so that
  /// location says nothing about a pushed screen: the pushed match carries
  /// its own. Use this for any "where am I" decision (is the list open, is
  /// Explore showing).
  Uri get topLocation {
    final configuration = routerDelegate.currentConfiguration;
    if (configuration.isEmpty) return Uri();
    final top = configuration.last;
    return (top is ImperativeRouteMatch ? top.matches : configuration).uri;
  }
}
