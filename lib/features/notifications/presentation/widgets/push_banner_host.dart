import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/app_push_banner.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_foreground_push_usecase.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Shows N.8 over the current screen when a push arrives while the app is
/// open (spec 008 US5, research R13, FR-023).
///
/// It sits above every route, in `MaterialApp.router`'s `builder`, and
/// draws [child] with the banner floating over it, under the status bar.
///
/// What it does with a message, in order:
/// 1. **Not signed in** ([signedIn] false, a guest included): the message is
///    dropped whole, with no refresh and no banner (FR-032). The listener is
///    always attached and the check is made per message, so a sign-in needs
///    no re-subscribing.
/// 2. **Signed in**: the shared list is reloaded, forced, so the badge and an
///    open list follow (FR-023).
/// 3. **The list is open** ([isListOpen]): no banner; the list itself shows
///    the new row.
/// 4. **Otherwise** the banner shows for [visibleFor]. A newer message
///    replaces it and restarts the time; a swipe up removes it; a tap
///    removes it and calls [onTap]. A message with neither title nor text
///    has nothing to show, so it only refreshes.
///
/// A banner on screen when the student signs out goes with the session.
/// Screen readers hear it announced when it appears, because the banner
/// itself is not a live region. Titles and texts are shown as the server
/// sent them (research R8).
class PushBannerHost extends StatefulWidget {
  /// Creates the host around [child].
  const PushBannerHost({
    required this.signedIn,
    required this.watchMessages,
    required this.loadNotifications,
    required this.isListOpen,
    required this.onTap,
    required this.child,
    super.key,
  });

  /// How long a banner stays when nobody touches it (N.8, about 4 s).
  static const Duration visibleFor = Duration(seconds: 4);

  /// Whether a student is signed in. A guest is not.
  final bool signedIn;

  /// The pushes that arrive while the app is open.
  final WatchForegroundPushUseCase watchMessages;

  /// Reloads the notifications through the shared store.
  final LoadNotificationsUseCase loadNotifications;

  /// Whether the notifications list is the screen on top now. The app layer
  /// answers it from the router, so this feature knows no route.
  final bool Function() isListOpen;

  /// The student tapped the banner; the app layer opens the list.
  final void Function(PushMessage message) onTap;

  /// The app below: the router's navigator.
  final Widget child;

  @override
  State<PushBannerHost> createState() => _PushBannerHostState();
}

class _PushBannerHostState extends State<PushBannerHost> {
  StreamSubscription<PushMessage>? _messages;
  Timer? _timer;
  PushMessage? _shown;

  // A new number per banner, so a replacing banner is a new widget: its
  // entrance plays again and a swiped one is never reused.
  int _serial = 0;

  @override
  void initState() {
    super.initState();
    _messages = widget
        .watchMessages(const NoParams())
        .listen(
          _onMessage,
          // The use case never fails; a stray error must not end the app.
          onError: (Object _) {},
        );
  }

  @override
  void didUpdateWidget(PushBannerHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Signed out (or expired) with a banner up: it belongs to the old
    // session.
    if (oldWidget.signedIn && !widget.signedIn) _hide();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_messages?.cancel());
    super.dispose();
  }

  void _onMessage(PushMessage message) {
    if (!mounted || !widget.signedIn) return;
    // The result is in the store's snapshot, which the badge and the list
    // follow. Never waited for: the banner must not lag behind the network.
    unawaited(
      widget.loadNotifications(const LoadNotificationsParams(force: true)),
    );
    if (widget.isListOpen()) return;
    final label = message.title ?? message.body;
    if (label == null) return;
    _timer?.cancel();
    _timer = Timer(PushBannerHost.visibleFor, _hide);
    setState(() {
      _shown = message;
      _serial++;
    });
    _announce(context.l10n.notificationsBannerLabel(label));
  }

  // The banner is not a live region, so a screen reader would stay silent
  // about it. Where the platform can't announce, the banner is still there
  // to be found by touch.
  void _announce(String label) {
    if (!MediaQuery.supportsAnnounceOf(context)) return;
    unawaited(SemanticsService.announce(label, Directionality.of(context)));
  }

  void _hide() {
    _timer?.cancel();
    _timer = null;
    if (!mounted || _shown == null) return;
    setState(() => _shown = null);
  }

  void _tapped(PushMessage message) {
    _hide();
    widget.onTap(message);
  }

  @override
  Widget build(BuildContext context) {
    final message = _shown;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (message != null)
          Positioned.fill(
            // Under the status bar and notch, not over them. Only the banner
            // takes touches: the rest of the layer lets them through.
            child: SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topCenter,
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.s10,
                    AppSpacing.s4,
                    AppSpacing.s10,
                    0,
                  ),
                  child: _Entrance(
                    key: ValueKey(_serial),
                    child: Material(
                      type: MaterialType.transparency,
                      child: _banner(message),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _banner(PushMessage message) {
    // With only a text, it takes the title's line; the banner then has no
    // second line.
    final title = message.title ?? message.body ?? '';
    final body = message.title == null ? '' : message.body ?? '';
    return AppPushBanner(
      title: title,
      body: body,
      semanticLabel: context.l10n.notificationsBannerLabel(title),
      onTap: () => _tapped(message),
      onDismissed: _hide,
    );
  }
}

/// Drops [child] in from above, unless the phone asks for no motion.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: still ? Duration.zero : AppMotion.stateChange,
      curve: Curves.easeOut,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: FractionalTranslation(
          translation: Offset(0, t - 1),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
