import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'notifications_list_state.freezed.dart';

/// Which of the list's frames shows.
enum NotificationsListView {
  /// The first load runs (N.10).
  loading,

  /// The list has notifications (N.2).
  content,

  /// The student has none (N.4).
  empty,

  /// The load failed for another reason than the connection (N.11).
  error,

  /// The load failed with no connection (N.12).
  offline,
}

/// The notifications list (N.2, N.4, N.10 – N.12; spec 008 US1, data-model
/// §3).
///
/// Later tasks add `readDuringVisit` and `message` (US2, T031), `highlightId`
/// (US6, T048) and `notificationsOff` (US4, T051).
@freezed
abstract class NotificationsListState with _$NotificationsListState {
  /// Creates a [NotificationsListState].
  ///
  /// [newItems] (unread, "New") and [earlierItems] (read, "Earlier") are each
  /// newest first and are grouped when the list loads: a read later in the
  /// visit doesn't move a row (FR-011). [refreshing] is true while a pull
  /// runs over the rows. [failure] is why the list is in the error or
  /// offline view.
  const factory NotificationsListState({
    @Default(NotificationsListView.loading) NotificationsListView view,
    @Default(<AppNotification>[]) List<AppNotification> newItems,
    @Default(<AppNotification>[]) List<AppNotification> earlierItems,
    @Default(false) bool refreshing,
    Failure? failure,
  }) = _NotificationsListState;

  const NotificationsListState._();

  /// Titles and texts are personal content: only the view and the counts are
  /// printed (FR-033).
  @override
  String toString() =>
      'NotificationsListState(view: ${view.name}, new: ${newItems.length}, '
      'earlier: ${earlierItems.length}, refreshing: $refreshing, '
      'failure: ${failure?.runtimeType})';
}
