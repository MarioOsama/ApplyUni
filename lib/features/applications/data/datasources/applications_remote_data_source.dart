import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/applications/data/models/my_applications_model.dart';

/// The `Application` endpoints the applications list reads (spec 007,
/// contracts/applications-documents-api.md).
///
/// Every call carries the session's token, so a 401 is an expiry. Every
/// method throws the client's typed `AppException`s and nothing else.
/// `Application/{id}` is added by the details story.
class ApplicationsRemoteDataSource {
  /// Creates the data source over [_client].
  const ApplicationsRemoteDataSource(this._client);

  final ApiClient _client;

  /// The student's applications, newest first (`GET Application/mine`).
  Future<MyApplicationsModel> getMine() => _client.get(
    ApiEndpoints.applicationMine,
    parse: MyApplicationsModel.fromData,
  );
}
