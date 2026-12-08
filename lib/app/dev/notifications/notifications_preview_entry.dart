import 'package:apply_uni_app/app/dev/notifications/notifications_preview_kinds.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';

/// One Notifications screens entry (spec 008, T029): the real list, in the
/// state Maro reviews, over a stub server. Labels are English: the page is
/// never user-facing (research R15 of spec 002).
final class NotificationsPreviewEntry {
  /// Creates an entry.
  const NotificationsPreviewEntry(
    this.title,
    this.subtitle,
    this.reply, {
    this.recovers = false,
    this.permission = NotificationPermission.granted,
    this.markReadFailsOnce = false,
  });

  /// The row's title, naming the frame.
  final String title;

  /// The row's second line.
  final String subtitle;

  /// How the stub server answers the list.
  final NotificationsPreviewReply reply;

  /// Whether Try again works after the first failure.
  final bool recovers;

  /// What the phone says about notifications: anything but granted shows N.7.
  final NotificationPermission permission;

  /// Whether the first mark as read is refused (N.13); Retry then works.
  final bool markReadFailsOnce;

  /// Whether the entry keeps animating (the placeholders), so it never
  /// settles.
  bool get animates => reply == NotificationsPreviewReply.never;

  /// Every entry, in review order: N.2, N.4, N.7, N.10 – N.13.
  static const List<NotificationsPreviewEntry> all = [
    NotificationsPreviewEntry(
      'N.2 Notifications list',
      'New and Earlier, long, Arabic and undated items; pull to refresh',
      NotificationsPreviewReply.list,
    ),
    NotificationsPreviewEntry(
      'N.4 Notifications empty',
      'Nothing yet, with Back to Explore',
      NotificationsPreviewReply.empty,
    ),
    NotificationsPreviewEntry(
      'N.7 Notifications turned off',
      'The banner above the list; Turn on answers yes and hides it',
      NotificationsPreviewReply.list,
      permission: NotificationPermission.deniedCanAsk,
    ),
    NotificationsPreviewEntry(
      'N.10 Notifications loading',
      'The placeholders; the request never ends',
      NotificationsPreviewReply.never,
    ),
    NotificationsPreviewEntry(
      'N.11 Notifications error',
      'Try again fails again',
      NotificationsPreviewReply.serverError,
    ),
    NotificationsPreviewEntry(
      'N.11 Error, then Try again works',
      'Try again shows the list',
      NotificationsPreviewReply.serverError,
      recovers: true,
    ),
    NotificationsPreviewEntry(
      'N.12 Notifications offline',
      'The offline bar; Try again fails again',
      NotificationsPreviewReply.noConnection,
    ),
    NotificationsPreviewEntry(
      'N.12 Offline, then Try again works',
      'Try again shows the list',
      NotificationsPreviewReply.noConnection,
      recovers: true,
    ),
    NotificationsPreviewEntry(
      'N.13 Mark as read fails',
      'Tap a new row: the note with Retry; Retry marks it',
      NotificationsPreviewReply.list,
      markReadFailsOnce: true,
    ),
  ];
}
