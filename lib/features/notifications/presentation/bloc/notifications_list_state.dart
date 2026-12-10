import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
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

/// A one-shot note the page shows once and then consumes (data-model §3).
///
/// The cubit sets it; the page shows it and calls `messageShown`, so a
/// rebuild never shows it twice.
@freezed
sealed class NotificationsMessage with _$NotificationsMessage {
  /// Nothing to show.
  const factory NotificationsMessage.none() = NotificationsMessageNone;

  /// The server refused to mark the notification [id] as read: N.13.
  const factory NotificationsMessage.markReadFailed(int id) =
      NotificationsMarkReadFailed;

  /// The phone had no connection when marking the notification [id] as read:
  /// N.13 with the offline wording.
  const factory NotificationsMessage.markReadOffline(int id) =
      NotificationsMarkReadOffline;
}

/// The notifications list (N.2, N.4, N.10 – N.12; spec 008 US1, US2, US4,
/// data-model §3).
@freezed
abstract class NotificationsListState with _$NotificationsListState {
  /// Creates a [NotificationsListState].
  ///
  /// [newItems] (unread, "New") and [earlierItems] (read, "Earlier") are each
  /// newest first and are grouped when the list loads: a read later in the
  /// visit doesn't move a row (FR-011). [refreshing] is true while a pull
  /// runs over the rows. [failure] is why the list is in the error or
  /// offline view.
  ///
  /// [readDuringVisit] holds the ids of rows the student read on this visit
  /// (a tap, whether or not the server has answered yet): they keep their
  /// place and show the read look. [message] is the one-shot note for the
  /// page. [highlightId] is the row a push opened (N.3): set only when that
  /// id is in the loaded list (FR-026a).
  ///
  /// [notificationsOff] is true while the phone doesn't let the app show
  /// notifications (N.7). It is read from the phone, not the server, so it
  /// belongs to no view: it survives every reload.
  const factory NotificationsListState({
    @Default(NotificationsListView.loading) NotificationsListView view,
    @Default(<AppNotification>[]) List<AppNotification> newItems,
    @Default(<AppNotification>[]) List<AppNotification> earlierItems,
    @Default(<int>{}) Set<int> readDuringVisit,
    @Default(NotificationsMessage.none()) NotificationsMessage message,
    @Default(false) bool refreshing,
    @Default(false) bool notificationsOff,
    Failure? failure,
    int? highlightId,
  }) = _NotificationsListState;

  const NotificationsListState._();

  /// Where a tap on the row [id] leads besides marking it read: the
  /// application a status notification names, or none (also for an id that is
  /// not in the list). The page does the navigation. PROVISIONAL (spec 009
  /// R16).
  NotificationTarget targetOf(int id) {
    for (final item in [...newItems, ...earlierItems]) {
      if (item.id == id) return item.target;
    }
    return const NotificationTarget.none();
  }

  /// Titles and texts are personal content: only the view and the counts are
  /// printed (FR-033).
  @override
  String toString() =>
      'NotificationsListState(view: ${view.name}, new: ${newItems.length}, '
      'earlier: ${earlierItems.length}, read: ${readDuringVisit.length}, '
      'message: ${message.runtimeType}, refreshing: $refreshing, '
      'highlight: ${highlightId != null}, off: $notificationsOff, '
      'failure: ${failure?.runtimeType})';
}
