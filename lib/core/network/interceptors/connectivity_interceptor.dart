import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:dio/dio.dart';

/// Fails a request with [NetworkException] before it is sent when the device
/// has no network interface.
///
/// The first interceptor, so an offline request never reaches the token read
/// or the network. A rejection here skips the later interceptors' `onError`,
/// which is why `DioApiClient` maps errors once more at the end.
class ConnectivityInterceptor extends Interceptor {
  /// Creates a [ConnectivityInterceptor] reading the connectivity service.
  ConnectivityInterceptor(this._connectivity);

  final ConnectivityService _connectivity;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    ConnectivityStatus status;
    try {
      status = await _connectivity.currentStatus();
    } on Object {
      // The platform check is only a hint. If it breaks, the request itself
      // finds out whether the server is reachable.
      status = ConnectivityStatus.online;
    }

    if (status == ConnectivityStatus.offline) {
      handler.reject(
        DioException(requestOptions: options, error: const NetworkException()),
      );
      return;
    }
    handler.next(options);
  }
}
