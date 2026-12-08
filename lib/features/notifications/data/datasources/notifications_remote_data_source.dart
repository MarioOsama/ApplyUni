import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/request_extras.dart';
import 'package:apply_uni_app/features/notifications/data/models/notification_model.dart';

/// The `Notifications` endpoints of the Abeer System API (spec 008,
/// contracts/notifications-api.md).
///
/// Every call carries the session's token, so a 401 is an expiry. Every
/// method throws the client's typed `AppException`s and nothing else.
class NotificationsRemoteDataSource {
  /// Creates the data source over [_client].
  const NotificationsRemoteDataSource(this._client);

  final ApiClient _client;

  /// The student's notifications (`GET Notifications/GetNotifications`).
  ///
  /// The reply is logged as an item count only: titles and texts are
  /// personal content (FR-033).
  Future<NotificationListModel> list() => _client.get(
    ApiEndpoints.notificationsList,
    parse: NotificationModel.parseList,
    extra: const {
      RequestExtras.logResponse: RequestExtras.logResponseCount,
    },
  );

  /// Marks the notification [id] as read
  /// (`POST Notifications/ReadNotification?id=`, no body).
  ///
  /// A 400 ("Notification not found" is the captured one) is a
  /// `ServerException(400)`.
  ///
  /// PROVISIONAL (spec 008 R3): no successful reply has been captured. A 2xx
  /// counts as done when its body is empty or `{success: true, …}`; any other
  /// 2xx body is a `ServerException`, so the row rolls back rather than look
  /// read when it may not be. The envelope is read here (`unwrap: false`)
  /// because the shared parser has no case for an empty 2xx body.
  Future<void> markRead(int id) async {
    final done = await _client.post<bool>(
      ApiEndpoints.notificationsRead,
      query: {'id': id},
      parse: _isDone,
      unwrap: false,
      // The count summary prints nothing for a reply that is not a list, so
      // only the status is logged (contract §4).
      extra: const {
        RequestExtras.logResponse: RequestExtras.logResponseCount,
      },
    );
    if (!done) throw const ServerException(200, null);
  }

  // PROVISIONAL (spec 008 R3): see [markRead].
  static bool _isDone(Object? json) {
    if (json == null) return true;
    return json is Map<Object?, Object?> && json['success'] == true;
  }
}
