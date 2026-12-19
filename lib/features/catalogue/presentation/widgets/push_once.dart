import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Lets a catalogue page open one screen at a time (contracts/
/// catalogue-routing.md §1, "Duplicate taps"; research R12).
///
/// A second tap while the first screen is opening, or open, pushes
/// nothing, so a quick double tap on a card can't stack the same screen
/// twice. The guard lifts when that screen is popped, or when the router
/// comes back to where this page pushed from by any other way: go_router
/// completes a push only on a pop, so a `go` that drops the screen (U.6's
/// "Browse by field", a re-tapped tab) would otherwise leave the page
/// locked for good.
mixin PushOnce<T extends StatefulWidget> on State<T> {
  GoRouter? _router;
  Uri? _from;
  bool _left = false;
  Object? _push;

  /// Pushes [location] unless a push from this page is still open.
  void pushOnce(String location) => _pushOnce<Object?>(location, null);

  /// Pushes [location] like [pushOnce], then calls [onResult] with what the
  /// screen pops with. It isn't called when the screen goes another way
  /// (a `go`), nor once this page is gone.
  void pushOnceForResult<R>(String location, ValueChanged<R?> onResult) =>
      _pushOnce<R>(location, onResult);

  void _pushOnce<R>(String location, ValueChanged<R?>? onResult) {
    if (_push != null) return;
    final router = GoRouter.of(context);
    final push = Object();
    _push = push;
    _router = router;
    // The top screen's location: the delegate's own `uri` stays on the
    // base route while screens are pushed over it.
    _from = router.state.uri;
    _left = false;
    router.routerDelegate.addListener(_onRouteChanged);
    unawaited(
      router
          .push<R>(location)
          .then((result) {
            if (mounted) onResult?.call(result);
          })
          .whenComplete(() {
            if (identical(_push, push)) _unlock();
          }),
    );
  }

  // Back where the push started, after having left it: the pushed screen
  // is gone, whether popped or dropped.
  void _onRouteChanged() {
    final uri = _router?.state.uri;
    if (uri != _from) {
      _left = true;
    } else if (_left) {
      _unlock();
    }
  }

  void _unlock() {
    _router?.routerDelegate.removeListener(_onRouteChanged);
    _router = null;
    _push = null;
  }

  @override
  void dispose() {
    _unlock();
    super.dispose();
  }
}
