import 'dart:convert';

import 'package:dio/dio.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';

/// A scripted response replaying `applications/<name>.json`: its status, its
/// headers and its body, re-encoded as the text the server sent (a null body
/// stays empty, like the bare 401).
FakeResponse applicationsResponse(String name, {Duration? delay}) {
  final data = fixture('applications/$name.json');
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
