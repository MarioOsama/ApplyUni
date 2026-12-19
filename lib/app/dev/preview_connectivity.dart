import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';

/// A [ConnectivityService] for the spec 007 previews (T066): it starts
/// online or offline, and [goOffline] drops the phone's connection once the
/// screen is up, so a list that has loaded shows the offline bar over its
/// rows and disables what needs a connection.
///
/// It sends no request; the previews never touch the app's own service.
final class PreviewConnectivity implements ConnectivityService {
  /// Creates the service, online unless [offline].
  PreviewConnectivity({bool offline = false})
    : _status = offline
          ? ConnectivityStatus.offline
          : ConnectivityStatus.online;

  ConnectivityStatus _status;
  final StreamController<ConnectivityStatus> _changes =
      StreamController<ConnectivityStatus>.broadcast();

  /// Drops the connection, telling every listener.
  void goOffline() {
    _status = ConnectivityStatus.offline;
    _changes.add(_status);
  }

  /// Ends the stream; call it when the entry is left.
  Future<void> close() => _changes.close();

  @override
  Future<ConnectivityStatus> currentStatus() async => _status;

  @override
  Stream<ConnectivityStatus> get onStatusChanged => _changes.stream;
}
