import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:dio/dio.dart';

/// Attaches `Authorization: Bearer <jwt>` to every non-public request
/// (CLAUDE.md §5).
///
/// - Public paths ([ApiEndpoints.isPublic]) never carry the header, even if
///   the caller set one, so the token cannot leak to the auth endpoints.
/// - Otherwise the stored token is attached when there is one. No token, or
///   a token read that fails, means no header: the server then answers 401,
///   which is the honest outcome.
class AuthInterceptor extends Interceptor {
  /// Creates an [AuthInterceptor] reading the token from secure storage.
  AuthInterceptor(this._secureStorage);

  static const String _header = 'Authorization';

  final SecureStorageService _secureStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (ApiEndpoints.isPublic(options.path)) {
      _removeAuthorization(options);
      handler.next(options);
      return;
    }

    String? token;
    try {
      token = await _secureStorage.readToken();
    } on Object {
      token = null;
    }
    if (token != null && token.isNotEmpty) {
      // Removed first so a caller's `authorization` in another casing can't
      // be sent next to ours.
      _removeAuthorization(options);
      options.headers[_header] = 'Bearer $token';
    }
    handler.next(options);
  }

  /// Removes the header in any casing: callers may pass a plain map.
  void _removeAuthorization(RequestOptions options) {
    options.headers.removeWhere(
      (key, _) => key.toLowerCase() == _header.toLowerCase(),
    );
  }
}
