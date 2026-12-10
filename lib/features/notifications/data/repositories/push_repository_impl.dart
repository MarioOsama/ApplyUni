import 'dart:async';

import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/notification_channel.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_permission_status.dart';
import 'package:apply_uni_app/features/notifications/data/models/push_message_mapper.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:flutter/foundation.dart';

/// The phone's push service for the app (spec 008, research R7, R10), and
/// auth's [PushAddressSource]: one object, so the address held in memory and
/// the "address in use" flag are one truth.
///
/// The push address is personal data. It lives here in memory only (the push
/// SDK keeps the real one) and is never logged: the logs say "present: yes"
/// or "no" and the type of a failure. Nothing here throws.
///
/// Two flags, both cleared only by a successful cancel (R7). "Address in use"
/// says the current address was sent with a session and not cancelled since;
/// it is set after a sign-in that carried an address, and lets most sign-ins
/// skip the network cancel. "Cancel owed" says a sign-out has not finished
/// cancelling it; it is set before the sign-out's cancel starts and is what
/// the app retries while nobody is signed in. They are apart because a session
/// that expired keeps its address in use but owes nothing (FR-031).
class PushRepositoryImpl implements PushRepository, PushAddressSource {
  /// Creates the repository over [source]; [settings] opens the phone's
  /// notification settings and says whether Android will still ask (R15).
  /// [platform] is [defaultTargetPlatform] unless a test passes one.
  PushRepositoryImpl({
    required PushMessagingDataSource source,
    required PreferencesService preferences,
    required AppLogger logger,
    AppSettingsOpener? settings,
    TargetPlatform? platform,
  }) : _source = source,
       _preferences = preferences,
       _logger = logger,
       _settings = settings ?? AppSettingsOpener(logger: logger),
       _platform = platform ?? defaultTargetPlatform;

  final PushMessagingDataSource _source;
  final PreferencesService _preferences;
  final AppLogger _logger;
  final AppSettingsOpener _settings;
  final TargetPlatform _platform;

  // The address in memory; null until one is fetched or after a cancel.
  String? _address;

  // The flags, mirrored in memory so [hasPendingCancel] can be synchronous.
  bool _inUse = false;
  bool _owed = false;

  // One fetch and one cancel at a time: prefetch and sign-in share them.
  Future<String?>? _fetching;
  Future<bool>? _cancelling;

  // Bumped when a cancel starts: a fetch that began before it carries the
  // old address and must not fill the cache.
  int _generation = 0;

  bool _launchTapTaken = false;
  StreamSubscription<String>? _refresh;

  @override
  Future<void> prepare() async {
    await _readFlags();
    // The SDK issues a new address now and then. Nothing can send it today
    // (no update endpoint, FR-027), so only the cache follows; the flag stays
    // set and the next sign-in swaps the address (R7).
    _refresh ??= _source.onAddressRefresh.listen(
      (address) {
        if (address.isNotEmpty) _address = address;
      },
      onError: (Object e) =>
          _logger.warning('Push address refresh failed: ${e.runtimeType}'),
    );
    try {
      await _source.setForegroundPresentationNone();
    } on Object catch (e) {
      _logger.warning('Push presentation set-up failed: ${e.runtimeType}');
    }
  }

  /// Stops listening for refreshed addresses. The app never calls it: the
  /// repository lives as long as the app.
  Future<void> dispose() async {
    await _refresh?.cancel();
    _refresh = null;
  }

  // --- Permission ---------------------------------------------------------

  // When the status can't be read, "granted" keeps the app quiet: no
  // pre-prompt and no "off" banner for a state nobody could confirm.
  @override
  Future<NotificationPermission> status() async {
    try {
      return await _permissionOf(await _source.permissionStatus());
    } on Object catch (e) {
      _logger.warning('Reading the permission failed: ${e.runtimeType}');
      return NotificationPermission.granted;
    }
  }

  // "Asked before" is recorded before the question shows, so a kill in the
  // middle of it still counts (R15).
  @override
  Future<NotificationPermission> request() async {
    await _markAskedBefore();
    try {
      return await _permissionOf(await _source.requestPermission());
    } on Object catch (e) {
      _logger.warning('Asking for the permission failed: ${e.runtimeType}');
      return status();
    }
  }

  @override
  Future<void> openSettings() async {
    try {
      await _settings.openNotificationSettings();
    } on Object catch (e) {
      _logger.warning('Opening notification settings failed: ${e.runtimeType}');
    }
  }

  // R15, what the student can still do about a refusal:
  //  - granted or provisional (an Android before 13 that allows them, too):
  //    nothing to do;
  //  - never asked: ask (the plugin tells "never asked" from "refused" on
  //    Android 13+ with its own record, so "denied" never means "never
  //    asked");
  //  - iOS refused: only Settings (iOS asks once);
  //  - Android refused: ask again while the system still shows the
  //    question, otherwise Settings. `canAskNotificationsAgain` is false
  //    before Android 13, where the question doesn't exist, so a switch
  //    turned off in Settings there reads "settings only", not an ask that
  //    would show nothing.
  Future<NotificationPermission> _permissionOf(
    PushPermissionStatus status,
  ) async {
    switch (status) {
      case PushPermissionStatus.authorized:
      case PushPermissionStatus.provisional:
        return NotificationPermission.granted;
      case PushPermissionStatus.notDetermined:
        return NotificationPermission.notDetermined;
      case PushPermissionStatus.deniedPermanently:
        return NotificationPermission.deniedSettingsOnly;
      case PushPermissionStatus.denied:
        if (_platform != TargetPlatform.android) {
          return NotificationPermission.deniedSettingsOnly;
        }
        return await _settings.canAskNotificationsAgain()
            ? NotificationPermission.deniedCanAsk
            : NotificationPermission.deniedSettingsOnly;
    }
  }

  // --- The pre-prompt flag ------------------------------------------------

  // A flag that can't be read counts as shown: better no sheet than one that
  // comes back at every visit.
  @override
  Future<bool> isPrePromptShown() async {
    try {
      return await _preferences.isNotificationsPrePromptShown();
    } on Object catch (e) {
      _logger.warning('Reading the pre-prompt flag failed: ${e.runtimeType}');
      return true;
    }
  }

  @override
  Future<void> markPrePromptShown() async {
    try {
      await _preferences.markNotificationsPrePromptShown();
    } on Object catch (e) {
      _logger.warning('Saving the pre-prompt flag failed: ${e.runtimeType}');
    }
  }

  // Written for the record (R15, T009); the plugin's own record decides what
  // the student can still do, so nothing reads it yet.
  Future<void> _markAskedBefore() async {
    try {
      await _preferences.markNotificationsAskedBefore();
    } on Object catch (e) {
      _logger.warning('Saving the asked flag failed: ${e.runtimeType}');
    }
  }

  // --- Messages and taps --------------------------------------------------

  // Android draws nothing for a push that arrives while the app is open, and
  // [prepare] tells iOS to draw none (FR-023): the in-app banner is the only
  // sign. A payload that can't be read becomes a message with no id and no
  // text rather than an error; a stream error is logged by type and dropped,
  // so the listener never sees one.
  @override
  Stream<PushMessage> get foregroundMessages => _source.onForegroundMessage
      .map(pushMessageFromMap)
      .handleError(
        (Object e) =>
            _logger.warning('Push message stream failed: ${e.runtimeType}'),
      );

  // T047 refines the taps.
  @override
  Stream<PushTapIntent> get taps => _source.onMessageOpened
      .map(_tapOf)
      .handleError(
        (Object e) =>
            _logger.warning('Push tap stream failed: ${e.runtimeType}'),
      );

  @override
  Future<PushTapIntent?> launchTap() async {
    // Handed out once, whatever the platform does.
    if (_launchTapTaken) return null;
    _launchTapTaken = true;
    try {
      final raw = await _source.initialMessage();
      return raw == null ? null : _tapOf(raw);
    } on Object catch (e) {
      _logger.warning('Reading the launch push failed: ${e.runtimeType}');
      return null;
    }
  }

  PushTapIntent _tapOf(Map<String, Object?> raw) {
    final message = pushMessageFromMap(raw);
    return PushTapIntent(
      notificationId: message.notificationId,
      contentType: message.contentType,
      value: message.value,
    );
  }

  // --- Notification area and channel -------------------------------------

  @override
  Future<void> clearDelivered() async {
    try {
      await _source.cancelAllDelivered();
    } on Object catch (e) {
      _logger.warning(
        'Clearing the notification area failed: ${e.runtimeType}',
      );
    }
  }

  @override
  Future<void> ensureChannel(String name) async {
    try {
      await _source.createChannel(notificationsChannelId, name);
    } on Object catch (e) {
      _logger.warning('Creating the push channel failed: ${e.runtimeType}');
    }
  }

  // --- The push address (R7) ---------------------------------------------

  @override
  bool get hasPendingCancel => _owed;

  @override
  String? currentAddress() => _address;

  @override
  Future<void> prefetchAddress() async {
    if (_address != null) return;
    await _fetchAddress();
  }

  @override
  Future<String?> addressForSignIn({required Duration timeout}) async {
    // One deadline for the whole sequence (cancel, then fetch): SC-006. Work
    // that ends after it may still fill the cache, but not the answer.
    try {
      return await _addressForSignIn().timeout(timeout, onTimeout: () => null);
    } on Object catch (e) {
      _logger.warning('Getting the sign-in address failed: ${e.runtimeType}');
      return null;
    }
  }

  Future<String?> _addressForSignIn() async {
    // The stored flag, not only the memory mirror: it is what survives a
    // restart.
    if (await _readInUse()) {
      // The address may belong to an earlier session. If it can't be
      // cancelled, send none rather than that one (FR-030). A successful
      // cancel also clears "owed".
      if (!await _cancelAddress()) return null;
      return _fetchAddress();
    }
    // Nothing was sent with a session, so no sign-out owes a cancel for it.
    if (_owed) await _setOwed(value: false);
    return _address ?? await _fetchAddress();
  }

  @override
  Future<void> markAddressInUse() => _setInUse(value: true);

  // Sign-out. The debt is written before the delete, so a kill in the middle
  // of the cancel still leaves it owed.
  @override
  Future<void> releaseAddress() async {
    await _setOwed(value: true);
    if (await _cancelAddress()) unawaited(prefetchAddress());
  }

  // The retry of a sign-out's cancel: the debt is already recorded.
  @override
  Future<void> cancelPendingAddress() async {
    if (await _cancelAddress()) unawaited(prefetchAddress());
  }

  // A fetch waits for a cancel in progress (it would return the address
  // being cancelled), and callers share one request.
  Future<String?> _fetchAddress() async {
    final cancelling = _cancelling;
    if (cancelling != null) await cancelling;
    final running = _fetching;
    if (running != null) return running;
    final fetch = _fetching = _doFetch();
    // After the assignment on purpose: a fetch that ends at once must not
    // be cleared before it is stored.
    unawaited(
      fetch.whenComplete(() {
        if (identical(_fetching, fetch)) _fetching = null;
      }),
    );
    return fetch;
  }

  Future<String?> _doFetch() async {
    final generation = _generation;
    try {
      final fetched = await _source.getAddress();
      final address = fetched != null && fetched.isNotEmpty ? fetched : null;
      _logger.debug(
        'Push address present: ${address == null ? 'no' : 'yes'}',
      );
      // A cancel started meanwhile: what came back is the cancelled address.
      if (generation != _generation) return null;
      if (address != null) _address = address;
      return address;
    } on Object catch (e) {
      _logger.warning('Fetching the push address failed: ${e.runtimeType}');
      return null;
    }
  }

  // True once the address is cancelled and the flag cleared; false when the
  // cancel failed, which keeps the flag so it is retried (R7).
  Future<bool> _cancelAddress() {
    final running = _cancelling;
    if (running != null) return running;
    final cancel = _cancelling = _doCancel();
    unawaited(
      cancel.whenComplete(() {
        if (identical(_cancelling, cancel)) _cancelling = null;
      }),
    );
    return cancel;
  }

  Future<bool> _doCancel() async {
    _generation++;
    _fetching = null;
    try {
      await _source.deleteAddress();
      _address = null;
      await _setInUse(value: false);
      await _setOwed(value: false);
      return true;
    } on Object catch (e) {
      _logger.warning('Cancelling the push address failed: ${e.runtimeType}');
      return false;
    }
  }

  Future<void> _readFlags() async {
    await _readInUse();
    try {
      _owed = await _preferences.isPushCancelOwed();
    } on Object catch (e) {
      _logger.warning('Reading the cancel flag failed: ${e.runtimeType}');
    }
  }

  Future<bool> _readInUse() async {
    try {
      _inUse = await _preferences.isPushAddressInUse();
    } on Object catch (e) {
      _logger.warning('Reading the address flag failed: ${e.runtimeType}');
    }
    return _inUse;
  }

  // The memory mirror changes first, so a failed write doesn't leave this
  // session believing the old value.
  Future<void> _setInUse({required bool value}) async {
    _inUse = value;
    try {
      await _preferences.setPushAddressInUse(value: value);
    } on Object catch (e) {
      _logger.warning('Saving the address flag failed: ${e.runtimeType}');
    }
  }

  Future<void> _setOwed({required bool value}) async {
    _owed = value;
    try {
      await _preferences.setPushCancelOwed(value: value);
    } on Object catch (e) {
      _logger.warning('Saving the cancel flag failed: ${e.runtimeType}');
    }
  }
}
