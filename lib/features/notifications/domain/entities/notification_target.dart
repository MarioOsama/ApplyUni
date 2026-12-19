import 'package:equatable/equatable.dart';

/// Where a notification leads when it is tapped (spec 009 FR-059, R16).
///
/// PROVISIONAL (spec 009 R16): the meaning of the server's `contentType` and
/// `value` comes from the backend guide only. No real application-status
/// notification has been captured; dev showed `contentType 6` with a GUID
/// `value`, which stays [NotificationTarget.none].
sealed class NotificationTarget extends Equatable {
  const NotificationTarget();

  /// Works the target out from the server's [contentType] and [value].
  ///
  /// An application target needs `contentType` 3 and a `value` that is a
  /// positive integer written in plain digits (a GUID, a sign, a decimal point
  /// or zero is "no target"). It never throws.
  factory NotificationTarget.fromServer({int? contentType, String? value}) {
    if (contentType != applicationStatusContentType || value == null) {
      return const NotificationTarget.none();
    }
    final text = value.trim();
    if (!RegExp(r'^[0-9]+$').hasMatch(text)) {
      return const NotificationTarget.none();
    }
    final id = int.tryParse(text);
    return id != null && id > 0
        ? NotificationTarget.applicationStatus(id)
        : const NotificationTarget.none();
  }

  /// A notification that names an application whose status changed.
  const factory NotificationTarget.applicationStatus(int id) =
      ApplicationStatusTarget;

  /// A notification that leads nowhere: spec 008's behaviour.
  const factory NotificationTarget.none() = NoNotificationTarget;

  /// The `contentType` the backend guide gives to an application-status
  /// notification. PROVISIONAL (spec 009 R16).
  static const int applicationStatusContentType = 3;
}

/// The application [id] whose status changed.
class ApplicationStatusTarget extends NotificationTarget {
  /// Creates the target.
  const ApplicationStatusTarget(this.id);

  /// The application's id (positive).
  final int id;

  @override
  List<Object?> get props => [id];
}

/// No target.
class NoNotificationTarget extends NotificationTarget {
  /// Creates the target.
  const NoNotificationTarget();

  @override
  List<Object?> get props => const [];
}
