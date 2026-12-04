import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_order.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/clear_delivered_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/get_notification_permission_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'notifications_list_state.dart';

/// The notifications list (N.2, N.4, N.10 – N.12; spec 008 US1).
///
/// [open] reads the list from the server through the loading view; [refresh]
/// is the pull, which keeps the rows on screen. Rows are grouped when a list
/// loads (FR-011). [tapRow] marks an unread row read at once and rolls it
/// back, with a one-shot `message`, when the server refuses (US2).
///
/// `open(highlight:)` is the push tap (US6, FR-025, FR-026a): once the list
/// has loaded, the notification is outlined and marked read when it is in
/// the list; if it is not, the list is asked for once more; if it is still
/// not there, nothing is outlined and nothing is sent. Highlight requests
/// that arrive while the page is open (a second tap) run the same flow
/// again through `highlightRequests`; the last one wins.
///
/// While the phone doesn't let the app show notifications, `notificationsOff`
/// is true and the page shows N.7's banner (US4, FR-020). It is read when the
/// list opens and when the app returns from the background
/// ([refreshPermission], which the page calls on resume), so a change made in
/// Settings shows without reopening the list; [turnOn] is the banner's "Turn
/// on". Without the two permission use cases the list never reports "off".
///
/// The cubit also follows the shared store: a list loaded elsewhere (a push
/// arrived while the page is open) regroups the rows, but a read mark, a
/// failed load or a load in flight changes nothing here.
///
/// Grouping rule for a row read during the visit (FR-011): it keeps its
/// place in "New", with the read look, until the student reloads the list
/// (open or pull). A list loaded elsewhere regroups every other row, but
/// leaves the rows read in this visit where they are, so nothing jumps
/// under the student's finger when a push arrives.
class NotificationsListCubit extends Cubit<NotificationsListState> {
  /// Creates the cubit. Call [open] to read the list.
  NotificationsListCubit({
    required LoadNotificationsUseCase loadNotifications,
    required WatchNotificationsUseCase watchNotifications,
    required MarkNotificationReadUseCase markNotificationRead,
    required ClearDeliveredNotificationsUseCase clearDeliveredNotifications,
    GetNotificationPermissionUseCase? getPermission,
    TurnOnNotificationsUseCase? turnOnNotifications,
    Stream<int?> highlightRequests = const Stream<int?>.empty(),
  }) : _load = loadNotifications,
       _clearDelivered = clearDeliveredNotifications,
       _getPermission = getPermission,
       _turnOn = turnOnNotifications,
       _markRead = markNotificationRead,
       super(const NotificationsListState()) {
    _changes = watchNotifications(const NoParams()).listen(_onSnapshot);
    _requests = highlightRequests.listen(
      (highlight) => unawaited(open(highlight: highlight)),
    );
  }

  final LoadNotificationsUseCase _load;
  final MarkNotificationReadUseCase _markRead;
  final ClearDeliveredNotificationsUseCase _clearDelivered;
  final GetNotificationPermissionUseCase? _getPermission;
  final TurnOnNotificationsUseCase? _turnOn;
  late final StreamSubscription<NotificationsSnapshot> _changes;
  late final StreamSubscription<int?> _requests;

  // What the last `open` was asked to outline, so Try again after a failed
  // first load still outlines it (FR-025).
  int? _requestedHighlight;

  bool _opened = false;

  // `loadedAt` of the list the rows come from: a snapshot with another one
  // is a new list; the same one is a read mark or a failure, which must not
  // regroup (FR-011).
  DateTime? _shownLoadedAt;

  // Ids whose mark-read request is in flight: one request per id at a time
  // (research R3). They keep the read look through a reload.
  final Set<int> _sending = {};

  // Each open, pull and close takes a new number; an older answer is dropped.
  int _generation = 0;

  // The same for the permission: a slow read that started before a newer one
  // must not overwrite it.
  int _permissionGeneration = 0;

  /// Reads the list from the server, through the loading view.
  ///
  /// It always asks the server (FR-007), and is also Try again on the error
  /// and offline views (through [tryAgain]). [highlight] is the notification
  /// a push pointed at: once the list has loaded it is outlined and marked
  /// read if the list has it; if not, the list is asked for once more; if it
  /// is still not there, nothing is outlined and nothing is marked (FR-026a).
  /// The returned future completes after that, mark request included.
  ///
  /// Opening the list also clears the app's pushes from the phone's
  /// notification area (FR-007a). That is fire and forget: the load never
  /// waits for it and never fails because of it.
  Future<void> open({int? highlight}) {
    _requestedHighlight = highlight;
    unawaited(_clearTray());
    // N.7 follows the phone: read it again each time the list opens, beside
    // the load, never in its way.
    unawaited(refreshPermission());
    return _loadFromServer(highlight: highlight);
  }

  /// Try again on the error and offline views: [open] with the highlight the
  /// last open asked for, which a failed load never outlined.
  Future<void> tryAgain() => open(highlight: _requestedHighlight);

  Future<void> _clearTray() async {
    try {
      await _clearDelivered(const NoParams());
    } on Object {
      // The use case never throws; this guard keeps a broken phone service
      // from becoming an unhandled error behind the list.
    }
  }

  /// Pull to refresh: asks the server again and keeps the rows on screen
  /// (`refreshing` true) until it answers.
  ///
  /// A pull that fails keeps the rows as they are: the spec is silent on it,
  /// so nothing is shown (the pull's spinner just ends). Called while no rows
  /// show (empty, error or offline), it behaves like [open].
  Future<void> refresh() async {
    if (state.view != NotificationsListView.content) return _loadFromServer();
    _opened = true;
    final generation = ++_generation;
    emit(state.copyWith(refreshing: true));
    final result = await _load(const LoadNotificationsParams(force: true));
    if (generation != _generation || isClosed) return;
    switch (result) {
      case Right(value: final snapshot):
        _show(snapshot);
      // A failure, 401 included (the session handler signs the student
      // out): the rows stay.
      case Left():
        emit(state.copyWith(refreshing: false));
    }
  }

  /// Reads the notification permission again and shows or hides N.7's banner
  /// to match (FR-020): when the list opens, and when the app returns from the
  /// background (the student may have changed it in Settings). Nothing is
  /// emitted when the answer is the one already shown. It never fails.
  Future<void> refreshPermission() async {
    final getPermission = _getPermission;
    if (getPermission == null) return;
    final generation = ++_permissionGeneration;
    final result = await getPermission(const NoParams());
    if (generation != _permissionGeneration || isClosed) return;
    if (result case Right(value: final permission)) _setOff(permission);
  }

  /// N.7's "Turn on": the system's question when it will still ask, the app's
  /// page in Settings when it won't (R15). An answer that allows them hides
  /// the banner at once; a refusal leaves it; when Settings opened, the banner
  /// follows the next [refreshPermission], on return.
  Future<void> turnOn() async {
    final turnOn = _turnOn;
    if (turnOn == null) return;
    // What the student does now outranks a read that is still running.
    final generation = ++_permissionGeneration;
    final result = await turnOn(const NoParams());
    if (generation != _permissionGeneration || isClosed) return;
    if (result case Right(value: final permission)) _setOff(permission);
  }

  void _setOff(NotificationPermission permission) {
    final off = permission != NotificationPermission.granted;
    if (off != state.notificationsOff) {
      emit(state.copyWith(notificationsOff: off));
    }
  }

  Future<void> _loadFromServer({int? highlight}) async {
    _opened = true;
    final generation = ++_generation;
    // The cubit starts in the loading view: the first open emits nothing new.
    final loading = NotificationsListState(
      notificationsOff: state.notificationsOff,
    );
    if (state != loading) emit(loading);
    final result = await _load(const LoadNotificationsParams(force: true));
    if (generation != _generation || isClosed) return;
    switch (result) {
      case Right(value: final snapshot):
        _show(snapshot);
        if (highlight != null) {
          await _revealHighlight(highlight, snapshot, generation);
        }
      // The session handler signs the student out and leaves the page: no
      // error view for it, and the shimmer stays until then.
      case Left(value: UnauthorizedFailure()):
        break;
      // Only a lost connection reads as offline; a timeout is an error with
      // Try again.
      case Left(value: NetworkFailure()):
        emit(
          NotificationsListState(
            view: NotificationsListView.offline,
            notificationsOff: state.notificationsOff,
          ),
        );
      case Left(value: final failure):
        emit(
          NotificationsListState(
            view: NotificationsListView.error,
            failure: failure,
            notificationsOff: state.notificationsOff,
          ),
        );
    }
  }

  // The highlight flow (data-model §3): outline and mark [id] read if the
  // list [first] has it; otherwise reload once and look again. A reload that
  // fails, or that still lacks the id, changes nothing: an id that is not in
  // the student's own list is never outlined or marked (FR-026a).
  Future<void> _revealHighlight(
    int id,
    NotificationsSnapshot first,
    int generation,
  ) async {
    var snapshot = first;
    if (!_contains(snapshot, id)) {
      final result = await _load(const LoadNotificationsParams(force: true));
      // A newer open (a second tap) owns the page now.
      if (generation != _generation || isClosed) return;
      if (result case Right(value: final reloaded)) {
        snapshot = reloaded;
        _show(snapshot);
      }
      if (!_contains(snapshot, id)) return;
    }
    emit(state.copyWith(highlightId: id));
    // A row that is already read only gets the outline: `tapRow` sends
    // nothing for it (FR-010).
    await tapRow(id);
  }

  bool _contains(NotificationsSnapshot snapshot, int id) =>
      snapshot.items?.any((item) => item.id == id) ?? false;

  /// The student tapped the row [id].
  ///
  /// Only an unread row in the list sends anything (FR-010); one whose mark
  /// is in flight ignores a second tap (research R3). The row shows the
  /// read look at once. If the server refuses, or the phone is offline, the
  /// row goes back to unread and [NotificationsListState.message] says why;
  /// a 401 shows nothing, the session handler takes over.
  Future<void> tapRow(int id) async {
    // N.13's Retry can outlive the page (the note floats on the root
    // messenger); a closed cubit must not emit.
    if (isClosed || state.view != NotificationsListView.content) return;
    final row = state.newItems.where((item) => item.id == id).firstOrNull;
    if (row == null ||
        row.isRead ||
        state.readDuringVisit.contains(id) ||
        _sending.contains(id)) {
      return;
    }
    _sending.add(id);
    emit(
      state.copyWith(
        readDuringVisit: {...state.readDuringVisit, id},
        message: const NotificationsMessage.none(),
      ),
    );
    final result = await _markRead(MarkNotificationReadParams(id));
    _sending.remove(id);
    if (isClosed) return;
    if (result case Left(value: final failure)) _rollBack(id, failure);
  }

  /// Sends the mark of [id] again: Retry on N.13.
  ///
  /// The row went back to unread when the first try failed, so this is
  /// [tapRow]; a row that is no longer unread sends nothing.
  Future<void> retry(int id) => tapRow(id);

  /// The page showed the current [NotificationsListState.message]: clears it
  /// so a rebuild doesn't show it again.
  void messageShown() {
    if (isClosed || state.message is NotificationsMessageNone) return;
    emit(state.copyWith(message: const NotificationsMessage.none()));
  }

  void _rollBack(int id, Failure failure) {
    if (state.view != NotificationsListView.content) return;
    emit(
      state.copyWith(
        readDuringVisit: {...state.readDuringVisit}..remove(id),
        // A 401 ends the session: the handler leaves the page, so no note.
        message: switch (failure) {
          UnauthorizedFailure() => const NotificationsMessage.none(),
          NetworkFailure() => NotificationsMessage.markReadOffline(id),
          _ => NotificationsMessage.markReadFailed(id),
        },
      ),
    );
  }

  void _onSnapshot(NotificationsSnapshot snapshot) {
    final items = snapshot.items;
    final loadedAt = snapshot.loadedAt;
    if (!_opened ||
        items == null ||
        loadedAt == null ||
        loadedAt == _shownLoadedAt ||
        snapshot.status != NotificationsLoadStatus.idle) {
      return;
    }
    _show(snapshot, keepVisitReads: true);
  }

  // [keepVisitReads]: a list loaded elsewhere leaves the rows read in this
  // visit in "New"; a list the student asked for regroups everything.
  void _show(NotificationsSnapshot snapshot, {bool keepVisitReads = false}) {
    _shownLoadedAt = snapshot.loadedAt;
    final items = snapshot.items ?? const <AppNotification>[];
    if (items.isEmpty) {
      emit(
        NotificationsListState(
          view: NotificationsListView.empty,
          notificationsOff: state.notificationsOff,
        ),
      );
      return;
    }
    final ids = {for (final item in items) item.id};
    final shownNew = {for (final item in state.newItems) item.id};
    // Rows read in this visit that stay in "New" (a list loaded elsewhere).
    final stay = keepVisitReads
        ? state.readDuringVisit.where(
            (id) => shownNew.contains(id) && ids.contains(id),
          )
        : const <int>[];
    final inNew = stay.toSet();
    // A row whose mark is still in flight keeps its read look, whatever the
    // reload brought: the server's list may not show the mark yet.
    final readLook = {...inNew, ..._sending.where(ids.contains)};
    emit(
      NotificationsListState(
        view: NotificationsListView.content,
        // The outline stays through a pull or a push, while its row is there.
        highlightId: ids.contains(state.highlightId) ? state.highlightId : null,
        newItems: newestFirst(
          items.where((item) => !item.isRead || inNew.contains(item.id)),
        ),
        earlierItems: newestFirst(
          items.where((item) => item.isRead && !inNew.contains(item.id)),
        ),
        readDuringVisit: readLook,
        message: state.message,
        notificationsOff: state.notificationsOff,
      ),
    );
  }

  @override
  Future<void> close() {
    _generation++;
    _permissionGeneration++;
    unawaited(_changes.cancel());
    unawaited(_requests.cancel());
    return super.close();
  }
}
