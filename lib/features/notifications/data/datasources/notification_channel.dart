/// The id of the Android notification channel the app's pushes use (spec 008,
/// R16).
///
/// It must equal the `default_notification_channel_id` meta-data in the
/// Android manifest: that is the channel the system draws pushes in while the
/// app is closed, and the app creates it at start under this id.
const String notificationsChannelId = 'notifications';
