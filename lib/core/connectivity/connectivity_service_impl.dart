import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// [ConnectivityService] backed by `connectivity_plus`.
class ConnectivityServiceImpl implements ConnectivityService {
  /// Creates the service. [connectivity] is injectable for tests.
  ConnectivityServiceImpl({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<ConnectivityStatus> currentStatus() async =>
      _toStatus(await _connectivity.checkConnectivity());

  @override
  Stream<ConnectivityStatus> get onStatusChanged =>
      _connectivity.onConnectivityChanged.map(_toStatus);

  // connectivity_plus 7.x reports every active interface, so a single
  // non-`none` entry (e.g. `[mobile, none]`) means the device is online.
  static ConnectivityStatus _toStatus(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none)
      ? ConnectivityStatus.online
      : ConnectivityStatus.offline;
}
