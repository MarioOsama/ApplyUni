import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/cancel_pending_push_address_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/ensure_notification_channel_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/prefetch_push_address_usecase.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Keeps the notifications fresh while the app runs (spec 008, research R19,
/// FR-014): it asks the shared store to load the list on app start, on
/// resume, on sign-in and when the phone is back online.
///
/// It also does the phone-side push work that has no screen (research R7):
/// it fetches the push address into memory on start, on resume and each time
/// Explore comes on screen, whoever is signed in (fetching sends nothing), so
/// a sign-in finds it ready; and it renames the Android channel when the
/// app's language changes.
///
/// While nobody is signed in, the same triggers retry a push cancel that an
/// earlier sign-out could not finish (FR-028, T042): never while signed in.
/// A session that expired owes no cancel (the "cancel owed" flag is set only
/// by a sign-out), so its address stays registered and its pushes keep
/// arriving (FR-031). The foreground-message drop for a signed-out
/// phone (FR-028, FR-032) is the banner host's (`PushBannerHost`, T045).
///
/// It sits above the router, inside the session's `AuthBloc`, and it is the
/// one place that knows when to load. The unread badge and the list only
/// follow the store, so they never trigger a load themselves, and they
/// agree (SC-001).
///
/// Only a signed-in student's notifications are loaded: for a guest, or
/// while nobody is signed in, every trigger does nothing (FR-032). Each
/// trigger has its own handler that checks the session, so the work that
/// belongs to a signed-out phone (later tasks) can join the same handlers.
///
/// Loads are throttled by the store (30 s), except the sign-in, which is
/// forced: the store may still hold an earlier student's list until it is
/// cleared at sign-out, and a new session must not show it.
class NotificationsLifecycleBinding extends StatefulWidget {
  /// Creates the binding around [child].
  const NotificationsLifecycleBinding({
    required this.loadNotifications,
    required this.watchConnectivity,
    required this.prefetchAddress,
    required this.cancelPendingAddress,
    required this.ensureChannel,
    required this.locationChanges,
    required this.currentPath,
    required this.child,
    super.key,
  });

  /// Loads the notifications through the shared store.
  final LoadNotificationsUseCase loadNotifications;

  /// The phone's connectivity, for the load when it is back online.
  final WatchConnectivityUseCase watchConnectivity;

  /// Fetches the push address into memory (R7, "Early fetch").
  final PrefetchPushAddressUseCase prefetchAddress;

  /// Retries the cancel of the push address that a sign-out could not finish
  /// (R7, "Cancel pending"); only while nobody is signed in.
  final CancelPendingPushAddressUseCase cancelPendingAddress;

  /// Creates the Android channel under a name; called with the new language's
  /// name when the language changes.
  final EnsureNotificationChannelUseCase ensureChannel;

  /// Notifies when the router's location changes (the router's delegate).
  /// The catalogue and the shell stay unaware: this is how the app layer
  /// learns that Explore came on screen.
  final Listenable locationChanges;

  /// The router's current path, without its query.
  final String Function() currentPath;

  /// The app below: the router.
  final Widget child;

  @override
  State<NotificationsLifecycleBinding> createState() =>
      _NotificationsLifecycleBindingState();
}

class _NotificationsLifecycleBindingState
    extends State<NotificationsLifecycleBinding>
    with WidgetsBindingObserver {
  StreamSubscription<ConnectivityStatus>? _connectivity;

  // The last status seen, so only an offline -> online change counts as
  // "regained": the stream starts with the current status, and a start that
  // is already online is not a recovery.
  ConnectivityStatus? _lastStatus;

  // Whether Explore was on screen at the last location change, so only the
  // step onto it fetches, not every change within it.
  bool _onExplore = false;

  bool get _signedIn => context.read<AuthBloc>().state.isSignedIn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
      ..addObserver(this)
      ..addPostFrameCallback((_) => _onStart());
    widget.locationChanges.addListener(_onLocation);
    _connectivity = widget
        .watchConnectivity(const NoParams())
        .listen(
          _onConnectivity,
          // The banner is best-effort; a platform error must not end the app.
          onError: (Object _) {},
        );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.locationChanges.removeListener(_onLocation);
    unawaited(_connectivity?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }

  // The app started with a saved session: the first frame is drawn, then
  // the list loads. A sign-in that follows is [_onSignedIn].
  void _onStart() {
    if (!mounted) return;
    // The cancel first: a fetch started after it waits for it, so the fresh
    // address is not the one being cancelled.
    _retryCancel();
    // Before the session check: the address is fetched for a guest and a
    // signed-out student too, so their next sign-in finds it.
    _prefetch();
    if (!_signedIn) return;
    _load();
  }

  // Back from the background: the store skips it when it loaded lately.
  void _onResume() {
    _retryCancel();
    _prefetch();
    if (!_signedIn) return;
    _load();
  }

  // The router moved. Coming onto Explore (a tab switch, a pop back, the
  // launch) fetches the address; moving within Explore's own screens, or
  // away from it, does not.
  void _onLocation() {
    final onExplore = widget.currentPath() == AppRoutes.explorePath;
    if (onExplore && !_onExplore) _prefetch();
    _onExplore = onExplore;
  }

  // The new language's name for the Android channel: creating a channel
  // again under the same id only renames it. Whoever is signed in.
  void _onLanguage(AppLanguage language) => unawaited(
    widget.ensureChannel(
      lookupAppLocalizations(language.locale).notificationsChannelName,
    ),
  );

  // The sign-out's own cancel is started by the notifications scope; this
  // is the retry for one that failed. The use case does nothing once the
  // cancel has succeeded, so every trigger may call it.
  void _retryCancel() {
    if (_signedIn) return;
    unawaited(widget.cancelPendingAddress(const NoParams()));
  }

  // Nothing waits for it, and it never fails; the result is only the cache.
  void _prefetch() => unawaited(widget.prefetchAddress(const NoParams()));

  // Forced: the sign-in is a new session (see the class comment).
  void _onSignedIn() => _load(force: true);

  void _onConnectivity(ConnectivityStatus status) {
    final regained =
        _lastStatus == ConnectivityStatus.offline &&
        status == ConnectivityStatus.online;
    _lastStatus = status;
    if (!regained) return;
    if (_signedIn) {
      _load();
    } else {
      _retryCancel();
    }
  }

  // The result is in the store's snapshot, which the badge and the list
  // follow; nothing to do with it here.
  void _load({bool force = false}) => unawaited(
    widget.loadNotifications(LoadNotificationsParams(force: force)),
  );

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<AuthBloc, AuthState>(
        // Only the step into a session: the saved session at launch is the
        // initial state, handled by [_onStart], and flags such as
        // `isNewAccount` flipping don't load again.
        listenWhen: (before, after) => !before.isSignedIn && after.isSignedIn,
        listener: (_, _) => _onSignedIn(),
      ),
      BlocListener<LocaleCubit, LocaleState>(
        // The start language is set by bootstrap before the first frame.
        listenWhen: (before, after) => before.language != after.language,
        listener: (_, state) => _onLanguage(state.language),
      ),
    ],
    child: widget.child,
  );
}
