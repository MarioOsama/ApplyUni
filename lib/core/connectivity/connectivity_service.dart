import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';

/// Reports the device's network connectivity.
///
/// Abstracted so the API layer and the connectivity cubit don't depend on
/// a platform plugin and can be tested with a mock.
abstract class ConnectivityService {
  /// Reads the connectivity status right now.
  Future<ConnectivityStatus> currentStatus();

  /// Emits a status each time the platform reports a connectivity change.
  Stream<ConnectivityStatus> get onStatusChanged;
}
