import 'dart:async';

import 'package:apply_uni_app/app/push_highlight_channel.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/router_location.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Sends every tap on a push to the right screen (spec 008 R12, FR-024 to
/// FR-026, contracts/push-and-routing.md §2).
///
/// Three things reach it: a tap while the app runs in the background (the
/// push repository's `taps`), the tap that launched the app (`launchTap`,
/// asked once after the first frame) and a tap on the in-app banner
/// ([handle], called by `App`). Where each goes:
///
/// - **Signed in**: the list is pushed on the root navigator, with the
///   notification to outline when the push names one. Launched by the tap:
///   Explore first, then the push, so back leads to Explore. When the list is
///   already on top it is not pushed again: the open list is asked to run its
///   highlight flow once more ([PushHighlightChannel]), so several taps in a
///   row end on the last one. A sheet or dialog open on the root navigator is
///   closed first.
/// - **A new account** still on Account created: `go` to the list, so the
///   guard carries it as the return location and "Start exploring" leads
///   there.
/// - **Signed out, not a guest** (expired, or signed out since the push):
///   Sign in, returning to the list. The guard would not carry the return
///   location itself, since the list is open to guests.
/// - **Guest**: the guest page (G.6) with no highlight; guests receive no
///   pushes, so this is a leftover push.
///
/// A push that names an application status (spec 009 R16, PROVISIONAL:
/// `contentType` 3 with the application's id as `value`) goes on to that
/// application's details, pushed over the list so back leads to the list. A
/// signed-out student goes through Sign in with the details as the return
/// location, and lands on them after signing in. Guests get G.6 as before.
///
/// A push with a missing or invalid id (not a positive integer) opens the
/// list with nothing outlined. Taps that arrive before the first frame are
/// held, the latest one only, and handled once the router is up. The session
/// is never "not known yet": it is restored before the app starts, so the
/// first frame is the only thing to wait for.
class PushTapRouter {
  /// Creates the router. Call [start] before the app is drawn.
  ///
  /// [authState] reads the session when a tap is handled, not when it
  /// arrives. [rootNavigator] is the router's root navigator, for closing a
  /// sheet or dialog that is open; null in tests that have none.
  PushTapRouter({
    required GoRouter router,
    required AuthState Function() authState,
    required PushRepository push,
    required PushHighlightChannel highlights,
    GlobalKey<NavigatorState>? rootNavigator,
  }) : _router = router,
       _authState = authState,
       _push = push,
       _highlights = highlights,
       _rootNavigator = rootNavigator;

  final GoRouter _router;
  final AuthState Function() _authState;
  final PushRepository _push;
  final PushHighlightChannel _highlights;
  final GlobalKey<NavigatorState>? _rootNavigator;

  StreamSubscription<PushTapIntent>? _taps;
  bool _ready = false;

  // The latest tap that came before the first frame; earlier ones would
  // only have been replaced by it.
  PushTapIntent? _pending;

  /// Starts listening for taps now, and, after the first frame, handles the
  /// held tap and the one that launched the app.
  ///
  /// Subscribing here, before the app is drawn, matters: the taps stream is
  /// a broadcast stream, which drops what arrives with nobody listening.
  void start() {
    _taps ??= _push.taps.listen(handle);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_onFirstFrame()),
    );
  }

  /// Stops listening.
  Future<void> dispose() async {
    await _taps?.cancel();
    _taps = null;
  }

  /// Sends a tap to its screen, or holds it until the app is up.
  ///
  /// [launched] is true for the tap that started the app.
  void handle(PushTapIntent intent, {bool launched = false}) {
    if (!_ready) {
      _pending = intent;
      return;
    }
    _open(intent, launched: launched);
  }

  // After the first frame the router is up. The launch tap came first, so it
  // goes before anything that was held.
  Future<void> _onFirstFrame() async {
    final launch = await _push.launchTap();
    _ready = true;
    if (launch != null) _open(launch, launched: true);
    final pending = _pending;
    _pending = null;
    if (pending != null) _open(pending);
  }

  void _open(PushTapIntent intent, {bool launched = false}) {
    final id = intent.notificationId;
    final highlight = id != null && id > 0 ? id : null;
    // PROVISIONAL (spec 009 R16): the application a status push names.
    final target = intent.target;
    final details = target is ApplicationStatusTarget
        ? AppRoutes.applicationDetailsPath(target.id)
        : null;
    switch (_authState()) {
      case Authenticated(:final isNewAccount):
        final location = AppRoutes.notificationsLocation(highlight: highlight);
        if (isNewAccount) {
          // The guard keeps the target as Account created's return location;
          // a status push returns to its application, as signed out does.
          _router.go(details ?? location);
        } else {
          _showList(location, highlight, launched: launched, details: details);
        }
      // Guests have no notifications and no highlight (FR-032), and no
      // application to open.
      case Guest():
        _showList(AppRoutes.notificationsLocation(), null, launched: launched);
      case Unauthenticated(:final reason):
        _router.go(
          Uri(
            path: AppRoutes.signInPath,
            queryParameters: {
              // As the guard's rule 8 does, so Sign in says why.
              if (reason == UnauthReason.expired)
                AppRoutes.reasonQuery: AppRoutes.reasonExpired,
              // A status push returns to its application; any other to the
              // list.
              AppRoutes.fromQuery:
                  details ??
                  AppRoutes.notificationsLocation(highlight: highlight),
            },
          ).toString(),
        );
    }
  }

  void _showList(
    String location,
    int? highlight, {
    required bool launched,
    String? details,
  }) {
    // A sheet or dialog on the root navigator would stay open under the
    // list; the tap closes it (spec edge case "a push while a sheet is
    // open").
    _rootNavigator?.currentState?.popUntil((route) => route.settings is Page);
    if (launched) {
      // The app started on whatever the guard chose; Explore is the page
      // back leads to.
      _router.go(AppRoutes.explorePath);
    } else if (_router.topLocation.path == AppRoutes.notificationsPath) {
      // The page below is the list (nobody listens when it is G.6).
      _highlights.request(highlight);
      _showDetails(details);
      return;
    } else if (details != null && _router.topLocation.path == details) {
      // The same application is already open over its list.
      return;
    }
    unawaited(_router.push<void>(location));
    _showDetails(details);
  }

  // The list is already below, so back from the details leads to it.
  void _showDetails(String? details) {
    if (details == null) return;
    unawaited(_router.push<void>(details));
  }
}
