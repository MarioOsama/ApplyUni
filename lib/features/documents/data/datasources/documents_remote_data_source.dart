import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/documents/data/models/documents_mine_model.dart';

/// The `Documents` endpoints of the Abeer System API (spec 007,
/// contracts/applications-documents-api.md).
///
/// Every call carries the session's token, so a 401 is an expiry. Every
/// method throws the client's typed `AppException`s and nothing else.
/// Upload, content and delete are added by their stories.
class DocumentsRemoteDataSource {
  /// Creates the data source over [_client].
  const DocumentsRemoteDataSource(this._client);

  final ApiClient _client;

  /// What the student has uploaded (`GET Documents/mine`): both slots,
  /// empty or filled.
  Future<DocumentsMineModel> getMine() => _client.get(
    ApiEndpoints.documentsMine,
    parse: DocumentsMineModel.fromData,
  );
}
