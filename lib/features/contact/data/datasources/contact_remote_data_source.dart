import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/request_extras.dart';
import 'package:apply_uni_app/features/contact/data/models/contact_request_model.dart';

/// The `ContactUs` endpoint of the Abeer System API (spec 009, research
/// R11).
///
/// It is not a public path, so the client sends the bearer token when there
/// is a session and none for a guest, who gets a 401 today. Every method
/// throws the client's typed `AppException`s and nothing else.
class ContactRemoteDataSource {
  /// Creates the data source over [_client].
  const ContactRemoteDataSource(this._client);

  final ApiClient _client;

  /// Sends [request] (`POST ContactUs/PostContactUs`).
  ///
  /// Completes on `data: true` (`contact/contact_success_200.json`); any
  /// other reply is a `ParseException`, so a changed reply can't pass as a
  /// sent message. The body is never logged: it is the student's own words
  /// (`RequestExtras.logBody`).
  Future<void> send(ContactRequestModel request) => _client.post<void>(
    ApiEndpoints.contactUs,
    body: request.toJson(),
    extra: const {RequestExtras.logBody: false},
    parse: _acknowledged,
  );

  static void _acknowledged(Object? data) {
    if (data != true) throw const ParseException();
  }
}
