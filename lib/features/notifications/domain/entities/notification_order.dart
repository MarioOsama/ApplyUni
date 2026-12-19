import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';

/// The list in the order the screen shows it (FR-002): unread first, then
/// read; inside each group the newest first by `sentAt` (items with no time
/// last), then the higher `id` first.
///
/// Returns a new list; [items] is not changed.
List<AppNotification> unreadFirst(List<AppNotification> items) {
  final sorted = List<AppNotification>.of(items)..sort(_compare);
  return sorted;
}

/// [items] newest first by `sentAt` (items with no time last), then the
/// higher `id` first, whatever their read flag: one group of the list.
///
/// Returns a new list; [items] is not changed.
List<AppNotification> newestFirst(Iterable<AppNotification> items) =>
    List<AppNotification>.of(items)..sort(_byNewest);

int _compare(AppNotification a, AppNotification b) {
  if (a.isRead != b.isRead) return a.isRead ? 1 : -1;
  return _byNewest(a, b);
}

int _byNewest(AppNotification a, AppNotification b) {
  final aTime = a.sentAt;
  final bTime = b.sentAt;
  if (aTime != null && bTime != null) {
    final byTime = bTime.compareTo(aTime);
    if (byTime != 0) return byTime;
  } else if (aTime != null) {
    return -1;
  } else if (bTime != null) {
    return 1;
  }
  return b.id.compareTo(a.id);
}
