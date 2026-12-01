import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';

/// A scripted response replaying `documents/<name>.json`: its status, its
/// headers and its body, re-encoded as the text the server sent (a null body
/// stays empty, like the bare 401 and 404).
FakeResponse documentsResponse(String name, {Duration? delay}) {
  final data = fixture('documents/$name.json');
  final body = data['body'];
  final headers = data['headers']! as Map<String, Object?>;
  return FakeResponse(
    statusCode: data['status']! as int,
    headers: {
      for (final MapEntry(:key, :value) in headers.entries) key: ['$value'],
      if (!headers.containsKey(Headers.contentTypeHeader))
        ...FakeResponse.jsonHeaders,
    },
    body: body == null ? null : jsonEncode(body),
    delay: delay,
  );
}

/// A scripted download replaying `documents/<name>.json` (`file_*_200`): its
/// status and headers (the `content-disposition` carries a specimen name),
/// with [bytes] as the body. The fixture holds only a note of the size and
/// magic, so the caller supplies the specimen bytes.
FakeResponse documentsFileResponse(
  String name,
  Uint8List bytes, {
  Duration? delay,
}) {
  final data = fixture('documents/$name.json');
  final headers = data['headers']! as Map<String, Object?>;
  return FakeResponse(
    statusCode: data['status']! as int,
    headers: {
      for (final MapEntry(:key, :value) in headers.entries) key: ['$value'],
    },
    bodyBytes: bytes,
    delay: delay,
  );
}
