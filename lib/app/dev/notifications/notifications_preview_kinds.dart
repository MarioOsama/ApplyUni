/// How the Notifications screens' stub server answers the list (spec 008,
/// T029).
enum NotificationsPreviewReply {
  /// The PROVISIONAL fixture's notifications (N.2).
  list,

  /// No notifications (N.4).
  empty,

  /// The request never ends (N.10).
  never,

  /// The server fails (N.11).
  serverError,

  /// The phone has no connection (N.12).
  noConnection,
}
