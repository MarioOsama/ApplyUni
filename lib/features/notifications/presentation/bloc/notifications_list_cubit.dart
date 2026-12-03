import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_order.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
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
  }) : _load = loadNotifications,
       _markRead = markNotificationRead,
       super(const NotificationsListState()) {
    _changes = watchNotifications(const NoParams()).listen(_onSnapshot);
  }

  final LoadNotificationsUseCase _load;
  final MarkNotificationReadUseCase _markRead;
  late final StreamSubscription<NotificationsSnapshot> _changes;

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

  /// Reads the list from the server, through the loading view.
  ///
  /// It always asks the server (FR-007), and is also Try again on the error
  /// and offline views. [highlight] is the notification a push pointed at.
  // TODO(T048): outline and mark read the `highlight` row; until then it is
  // ignored.
  Future<void> open({int? highlight}) => _loadFromServer();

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

  Future<void> _loadFromServer() async {
    _opened = true;
    final generation = ++_generation;
    // The cubit starts in the loading view: the first open emits nothing new.
    if (state != const NotificationsListState()) {
      emit(const NotificationsListState());
    }
    final result = await _load(const LoadNotificationsParams(force: true));
    if (generation != _generation || isClosed) return;
    switch (result) {
      case Right(value: final snapshot):
        _show(snapshot);
      // The session handler signs the student out and leaves the page: no
      // error view for it, and the shimmer stays until then.
      case Left(value: UnauthorizedFailure()):
        break;
      // Only a lost connection reads as offline; a timeout is an error with
      // Try again.
      case Left(value: NetworkFailure()):
        emit(
          const NotificationsListState(view: NotificationsListView.offline),
        );
      case Left(value: final failure):
        emit(
          NotificationsListState(
            view: NotificationsListView.error,
            failure: failure,
          ),
        );
    }
  }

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
      emit(const NotificationsListState(view: NotificationsListView.empty));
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
        newItems: newestFirst(
          items.where((item) => !item.isRead || inNew.contains(item.id)),
        ),
        earlierItems: newestFirst(
          items.where((item) => item.isRead && !inNew.contains(item.id)),
        ),
        readDuringVisit: readLook,
        message: state.message,
      ),
    );
  }

  @override
  Future<void> close() {
    _generation++;
    unawaited(_changes.cancel());
    return super.close();
  }
}
