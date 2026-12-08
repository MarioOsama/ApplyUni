/// Whether the phone lets the app show notifications (spec 008,
/// data-model §5).
///
/// An Android version that needs no permission reports [granted].
enum NotificationPermission {
  /// Notifications are allowed.
  granted,

  /// The student was never asked, so the system question can still be shown.
  notDetermined,

  /// Refused, but Android will still show the system question.
  deniedCanAsk,

  /// Refused for good: only the phone's settings can change it.
  deniedSettingsOnly,
}
