import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_order.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'notifications_list_state.dart';

/// The notifications list (N.2, N.4, N.10 – N.12; spec 008 US1).
///
/// [open] reads the list from the server through the loading view; [refresh]
/// is the pull, which keeps the rows on screen. Rows are grouped when a list
/// loads (FR-011). The cubit also follows the shared store: a list loaded
/// elsewhere (a push arrived while the page is open) regroups the rows, but
/// a read mark, a failed load or a load in flight changes nothing here.
class NotificationsListCubit extends Cubit<NotificationsListState> {
  /// Creates the cubit. Call [open] to read the list.
  NotificationsListCubit({
    required LoadNotificationsUseCase loadNotifications,
    required WatchNotificationsUseCase watchNotifications,
  }) : _load = loadNotifications,
       super(const NotificationsListState()) {
    _changes = watchNotifications(const NoParams()).listen(_onSnapshot);
  }

  final LoadNotificationsUseCase _load;
  late final StreamSubscription<NotificationsSnapshot> _changes;

  bool _opened = false;

  // `loadedAt` of the list the rows come from: a snapshot with another one
  // is a new list; the same one is a read mark or a failure, which must not
  // regroup (FR-011).
  DateTime? _shownLoadedAt;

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
    _show(snapshot);
  }

  void _show(NotificationsSnapshot snapshot) {
    _shownLoadedAt = snapshot.loadedAt;
    final items = snapshot.items ?? const <AppNotification>[];
    if (items.isEmpty) {
      emit(const NotificationsListState(view: NotificationsListView.empty));
      return;
    }
    // `unreadFirst` sorts the unread rows before the read ones, each group
    // newest first, so filtering keeps each group's order.
    final sorted = unreadFirst(items);
    emit(
      NotificationsListState(
        view: NotificationsListView.content,
        newItems: sorted.where((item) => !item.isRead).toList(),
        earlierItems: sorted.where((item) => item.isRead).toList(),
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
