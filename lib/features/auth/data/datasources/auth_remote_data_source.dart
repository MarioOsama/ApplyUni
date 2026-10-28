import 'dart:convert';

import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';

/// The auth endpoints of the Abeer System API (contracts/auth-api.md).
///
/// Every method throws 001's typed `AppException`s and nothing else.
class AuthRemoteDataSource {
  /// Creates the data source over [_client].
  const AuthRemoteDataSource(this._client);

  final ApiClient _client;

  /// Signs in with [request].
  Future<LoginResponseModel> login(LoginRequestModel request) => _client.post(
    ApiEndpoints.authLogin,
    body: request.toJson(),
    parse: (json) => LoginResponseModel.fromJson(_asMap(json)),
  );

  /// Creates a student account with [request]. The reply holds no session.
  Future<CreateAccountResponseModel> create(
    CreateAccountRequestModel request,
  ) => _client.post(
    ApiEndpoints.authCreate,
    body: request.toJson(),
    parse: (json) => CreateAccountResponseModel.fromJson(_asMap(json)),
  );

  /// Tells the server the session with [token] ended.
  ///
  /// The token is passed explicitly because sign-out clears storage before
  /// this runs, so the auth interceptor has none to add (research R5). The
  /// body is the JSON string `""` that Swagger asks for; spec 009 decides
  /// whether it should be the device token. The reply is ignored: today it
  /// is a redirect, which the client reports as an `UnknownException`.
  Future<void> logout(String token) => _client.post<void>(
    ApiEndpoints.authLogout,
    body: jsonEncode(''),
    headers: {'Authorization': 'Bearer $token'},
    unwrap: false,
    parse: (_) {},
  );

  // The parser hands over `Object?`. Anything but a JSON object throws here,
  // and the client turns that into a ParseException.
  static Map<String, dynamic> _asMap(Object? json) => switch (json) {
    final Map<String, dynamic> map => map,
    _ => throw const FormatException('Expected a JSON object'),
  };
}
