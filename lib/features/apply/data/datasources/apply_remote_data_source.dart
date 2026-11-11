import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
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
  /// R7).
  Future<SubmitApplicationResponseModel> submit(ApplyRequestModel request) =>
      _client.post(
        ApiEndpoints.applicationApply,
        body: request.toJson(),
        parse: (json) => SubmitApplicationResponseModel.fromJson(_asMap(json)),
      );

  /// The server's message when the student has no application yet.
  static const String noApplicationMessage = 'No application yet.';

  /// The student's past applications (`GET Application/mine`).
  ///
  /// The server answers 400 "No application yet." when there is none; that
  /// is an empty list, not a failure (research R8). Every other 400 and
  /// every other failure is thrown as the client maps it. The list shape is
  /// PROVISIONAL: `data` may be one object or a list.
  Future<List<PastApplicationModel>> getPastApplications() async {
    try {
      return await _client.get(
        ApiEndpoints.applicationMine,
        parse: PastApplicationModel.listFromData,
      );
    } on ServerException catch (e) {
      if (e.statusCode == 400 &&
          e.message?.trim().toLowerCase() ==
              noApplicationMessage.toLowerCase()) {
        return const [];
      }
      rethrow;
    }
  }

  // The parser hands over `Object?`. Anything but a JSON object throws here,
  // and the client turns that into a ParseException.
  static Map<String, dynamic> _asMap(Object? json) => switch (json) {
    final Map<String, dynamic> map => map,
    _ => throw const FormatException('Expected a JSON object'),
  };
}
