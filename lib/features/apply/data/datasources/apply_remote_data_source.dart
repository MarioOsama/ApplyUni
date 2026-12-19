import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_country_model.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:apply_uni_app/features/apply/data/models/past_application_model.dart';
import 'package:apply_uni_app/features/apply/data/models/submit_application_response_model.dart';

/// The application endpoints of the Abeer System API (spec 006,
/// contracts/apply-saved-api.md §2).
///
/// Every call carries the session's token, so a 401 is an expiry. Every
/// method throws the client's typed `AppException`s and nothing else.
class ApplyRemoteDataSource {
  /// Creates the data source over [_client].
  const ApplyRemoteDataSource(this._client);

  final ApiClient _client;

  /// Sends one application (`POST Application/apply`). The default 30 s
  /// wait is enough: every captured send answered in under 1.3 s (research
  /// R7, R16).
  Future<SubmitApplicationResponseModel> submit(ApplyRequestModel request) =>
      _client.post(
        ApiEndpoints.applicationApply,
        body: request.toJson(),
        parse: (json) => SubmitApplicationResponseModel.fromJson(_asMap(json)),
      );

  /// The student's past applications, newest first (`GET Application/mine`,
  /// contracts §2.2). A student with none gets 200 and an empty list (there
  /// is no 400 "No application yet." any more; research R16). Every failure
  /// is thrown as the client maps it.
  Future<List<PastApplicationModel>> getPastApplications() => _client.get(
    ApiEndpoints.applicationMine,
    parse: PastApplicationModel.listFromData,
  );

  /// The countries the server accepts (`GET Dropdowns/Countries`, contracts
  /// §2.3; research R17): 239 entries on dev, `[]` before 2026-11-22. The
  /// call carries the session's token (prod answers 401 without one).
  Future<List<ApplyCountryModel>> getCountries() => _client.get(
    ApiEndpoints.dropdownCountries,
    parse: ApplyCountryModel.listFromData,
  );

  // The parser hands over `Object?`. Anything but a JSON object throws here,
  // and the client turns that into a ParseException.
  static Map<String, dynamic> _asMap(Object? json) => switch (json) {
    final Map<String, dynamic> map => map,
    _ => throw const FormatException('Expected a JSON object'),
  };
}
