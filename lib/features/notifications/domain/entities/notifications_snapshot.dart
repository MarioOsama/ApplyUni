import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:equatable/equatable.dart';

/// What the last `refresh()` of the notifications store is doing or did.
enum NotificationsLoadStatus {
  /// Nothing is loading and the last load (if any) worked.
  idle,

  /// A load is in flight. The previous items, if any, are still shown.
  loading,

  /// The last load failed. The previous items, if any, are still kept.
  failure,
}

/// The notifications the app holds for the signed-in student, shared by the
/// list and the unread badge (spec 008, data-model §2).
class NotificationsSnapshot extends Equatable {
  /// Creates a snapshot. With no arguments it is the state before anything
  /// was loaded.
  const NotificationsSnapshot({
    this.items,
    this.pendingReads = const {},
    this.status = NotificationsLoadStatus.idle,
    this.failure,
    this.loadedAt,
  });

  /// The last loaded list, in the server's order; null until a load worked
  /// in this session.
  final List<AppNotification>? items;

  /// Ids marked read optimistically whose request is still in flight.
  final Set<int> pendingReads;

  /// What the last refresh is doing or did.
  final NotificationsLoadStatus status;

  /// Why the last refresh failed; set only while [status] is
  /// [NotificationsLoadStatus.failure]. A phone offline gives a
  /// `NetworkFailure`.
  final Failure? failure;

  /// When the last load worked; the 30 s throttle reads it (research R9).
  final DateTime? loadedAt;

  /// How many notifications the student has not read: the badge.
  ///
  /// Null when nothing was loaded yet. An item marked read optimistically
  /// is not counted, so the badge drops at once (FR-008).
  int? get unreadCount {
    final list = items;
    if (list == null) return null;
    return list
        .where((item) => !item.isRead && !pendingReads.contains(item.id))
        .length;
  }

  /// A copy with the given fields changed. [clearFailure] drops [failure].
  NotificationsSnapshot copyWith({
    List<AppNotification>? items,
    Set<int>? pendingReads,
    NotificationsLoadStatus? status,
    Failure? failure,
    bool clearFailure = false,
    DateTime? loadedAt,
  }) => NotificationsSnapshot(
    items: items ?? this.items,
    pendingReads: pendingReads ?? this.pendingReads,
    status: status ?? this.status,
    failure: clearFailure ? null : failure ?? this.failure,
    loadedAt: loadedAt ?? this.loadedAt,
  );

  @override
  List<Object?> get props => [items, pendingReads, status, failure, loadedAt];

  // Items hold titles and texts, which are personal content: only counts
  // and the failure's type are printed (FR-033).
  @override
  String toString() =>
      'NotificationsSnapshot(items: ${items?.length}, '
      'pending: ${pendingReads.length}, status: ${status.name}, '
      'failure: ${failure?.runtimeType})';
}
