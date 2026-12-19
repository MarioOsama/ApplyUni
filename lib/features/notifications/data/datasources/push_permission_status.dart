/// What the phone's push service says about the notification permission
/// (spec 008, R15).
///
/// It mirrors the push SDK's answer one to one, so this data source needs no
/// platform rules. The repository maps it to the domain's
/// `NotificationPermission` and decides what "denied" means on each platform
/// (iOS can never ask again; Android can, until the system stops showing the
/// question).
enum PushPermissionStatus {
  /// Notifications are allowed. Also what an Android version that needs no
  /// permission reports.
  authorized,

  /// Allowed quietly (iOS provisional): delivered without sound or banner.
  provisional,

  /// The student was never asked.
  notDetermined,

  /// Refused. On Android the system may still show the question; on iOS only
  /// the phone's settings can change it.
  denied,

  /// Refused for good (Android 13+, asked before and no rationale): only the
  /// phone's settings can change it. iOS never reports this.
  deniedPermanently,
}
