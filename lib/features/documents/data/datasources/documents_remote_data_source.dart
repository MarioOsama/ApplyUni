import 'dart:typed_data';

import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:apply_uni_app/features/documents/data/models/documents_mine_model.dart';
import 'package:apply_uni_app/features/documents/data/models/uploaded_document_model.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:dio/dio.dart';

/// The `Documents` endpoints of the Abeer System API (spec 007,
/// contracts/applications-documents-api.md).
///
/// Every call carries the session's token, so a 401 is an expiry. Every
/// method throws the client's typed `AppException`s and nothing else. A 404
/// on [getContent] or [delete] (a missing, deleted or another student's
/// file) is a `ServerException(404)`: the repository tells it apart.
class DocumentsRemoteDataSource {
  /// Creates the data source over [_client].
  const DocumentsRemoteDataSource(this._client);

  /// How long a document may take to send: 300 s (research R8, approved by
  /// Maro). A 15 MB file on a slow mobile line outlasts the client's
  /// default.
  static const Duration uploadSendTimeout = Duration(seconds: 300);

  /// How long to wait for the reply once the file is sent: 90 s (research
  /// R8, approved by Maro). The server stores the file before it answers.
  static const Duration uploadReceiveTimeout = Duration(seconds: 90);

  final ApiClient _client;

  /// What the student has uploaded (`GET Documents/mine`): both types, each
  /// with its files, and the most attachments the server allows.
  Future<DocumentsMineModel> getMine() => _client.get(
    ApiEndpoints.documentsMine,
    parse: DocumentsMineModel.fromData,
  );

  /// Sends [file] as a [type] document (`POST Documents/upload`, multipart
  /// `Type` and one `File`).
  ///
  /// [onProgress] hears the bytes sent; [cancelToken] stops the call with a
  /// `RequestCancelledException`. The reply only confirms the upload (it
  /// lists the file stored, the first of `files`; a 200 with none is a parse
  /// failure): the list is reloaded afterwards. A passport replaces the
  /// stored one in place, an attachment is added; the 11th attachment is a
  /// 400.
  Future<UploadedDocumentModel> upload({
    required DocumentType type,
    required PickedFile file,
    void Function(UploadProgress progress)? onProgress,
    CancelToken? cancelToken,
  }) async => _client.upload(
    ApiEndpoints.documentsUpload,
    data: FormData.fromMap({
      'Type': type.wireValue,
      'File': await MultipartFile.fromFile(
        file.path,
        filename: file.name,
        contentType: DioMediaType.parse(_contentType(file.kind)),
      ),
    }),
    parse: UploadedDocumentModel.fromData,
    onProgress: onProgress,
    cancelToken: cancelToken,
    sendTimeout: uploadSendTimeout,
    receiveTimeout: uploadReceiveTimeout,
  );

  /// The bytes of the file with the server id [id], for the preview
  /// (`GET Documents/file/{id}`).
  ///
  /// The reply is the raw file, with its own `Content-Type` and a
  /// `Content-Disposition` that names it: neither is read here, and the
  /// bytes and the header are never logged.
  Future<Uint8List> getContent(int id) =>
      _client.getBytes(ApiEndpoints.documentsFile(id));

  /// Removes the file with the server id [id] (`DELETE Documents/{id}`).
  ///
  /// The reply only confirms the id; the caller reads nothing from it.
  Future<void> delete(int id) async {
    await _client.delete<Object?>(
      ApiEndpoints.documentsDelete(id),
      parse: (json) => json,
    );
  }

  // An unknown kind never gets here (the picker refuses it). If it did, it
  // is sent as plain bytes and the server refuses it, rather than claiming a
  // type the content doesn't have.
  static String _contentType(FileKind kind) => switch (kind) {
    FileKind.pdf => 'application/pdf',
    FileKind.jpg => 'image/jpeg',
    FileKind.png => 'image/png',
    FileKind.unknown => 'application/octet-stream',
  };
}
