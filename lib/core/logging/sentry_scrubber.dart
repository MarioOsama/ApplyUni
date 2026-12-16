import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Removes personal data and secrets from Sentry events and breadcrumbs
/// before they leave the device.
///
/// Its methods are meant to be assigned directly to
/// `SentryFlutterOptions.beforeSend` and `beforeBreadcrumb`. All text and
/// map redaction is delegated to [Redactor], so the rules match the logs.
class SentryScrubber {
  /// Creates a [SentryScrubber] that redacts with [_redactor].
  const SentryScrubber(this._redactor);

  final Redactor _redactor;

  // Redactor has no `cookie` key rule, and the request constructor would
  // copy a Cookie header back into `cookies`, so they are dropped by name.
  // A download's `Content-Disposition` names the student's file (spec 007
  // FR-030), so it is dropped whole, wherever a header map shows up.
  static const Set<String> _droppedHeaders = {
    'cookie',
    'set-cookie',
    'content-disposition',
  };

  // JSON keys of `contexts.device` that identify an install or a device.
  static const String _deviceInstallIdKey = 'id';
  static const String _deviceUniqueIdentifierKey = 'device_unique_identifier';

  // Mirrors `Contexts.defaultFields`, which is internal to the SDK.
  static const Set<String> _sdkContextKeys = {
    SentryApp.type,
    SentryDevice.type,
    SentryOperatingSystem.type,
    SentryRuntime.listType,
    SentryRuntime.type,
    SentryGpu.type,
    SentryBrowser.type,
    SentryCulture.type,
    SentryTraceContext.type,
    SentryResponse.type,
    SentryFeedback.type,
    SentryFeatureFlags.type,
  };

  /// Scrubs [event] in place and returns it, or returns `null` to drop it.
  ///
  /// - The request body, cookies and env are dropped; its headers, URL
  ///   query and query string are redacted.
  /// - The message, exception values, `extra`, tags, custom contexts and
  ///   breadcrumbs are redacted.
  /// - The user is removed (with its id, IP address and `geo`), and so are
  ///   the device name, the device's install id (`id`) and unique identifier,
  ///   the app's device hash, and the response context's headers, cookies and
  ///   body (FR-016).
  /// - The trace context is kept so the event stays linked to its trace.
  ///
  /// By this point the SDK has already turned the throwable into
  /// [SentryEvent.exceptions], so those are what get redacted.
  SentryEvent? beforeSend(SentryEvent event, Hint hint) {
    // The SDK sends the event as it stands when this callback throws, which
    // could be half-scrubbed, so any failure drops the event instead.
    try {
      return _scrubEvent(event);
    } on Object {
      return null;
    }
  }

  /// Returns [crumb] with its message and data redacted.
  ///
  /// A `null` crumb stays `null`, and a crumb that cannot be scrubbed is
  /// dropped.
  Breadcrumb? beforeBreadcrumb(Breadcrumb? crumb, Hint hint) {
    if (crumb == null) return null;
    // Same reason as in beforeSend: the SDK keeps the crumb if this throws.
    try {
      return _scrubBreadcrumb(crumb);
    } on Object {
      return null;
    }
  }

  SentryEvent _scrubEvent(SentryEvent event) {
    final message = event.message;
    if (message != null) {
      message
        ..formatted = _redactor.redactText(message.formatted)
        ..template = _redactNullableText(message.template)
        ..params = _redactList(message.params);
    }

    for (final exception in event.exceptions ?? const <SentryException>[]) {
      exception.value = _redactNullableText(exception.value);
    }

    _scrubContexts(event.contexts);
    _scrubExtra(event);

    final request = event.request;
    event
      ..request = request == null ? null : _scrubRequest(request)
      ..tags = _redactTags(event.tags)
      ..breadcrumbs = event.breadcrumbs?.map(_scrubBreadcrumb).toList()
      ..user = null;
    return event;
  }

  void _scrubExtra(SentryEvent event) {
    // `extra` is deprecated but the SDK still uploads it, so it is scrubbed.
    // ignore: deprecated_member_use
    final extra = event.extra;
    // Writing it back is the same deprecated member.
    // ignore: deprecated_member_use
    event.extra = _redactNullableMap(extra);
  }

  Breadcrumb _scrubBreadcrumb(Breadcrumb crumb) {
    final data = crumb.data;
    crumb.message = _redactNullableText(crumb.message);
    if (data != null) {
      final redacted = _redactMap(_withoutDroppedHeaders(data));
      // HTTP and navigation breadcrumbs carry URLs whose query values are
      // not caught by the text rules (for example `sheetId=123`).
      final url = redacted['url'];
      if (url is String) redacted['url'] = _redactUrl(url);
      final query = redacted['http.query'];
      if (query is String) redacted['http.query'] = _redactQuery(query);
      crumb.data = redacted;
    }
    return crumb;
  }

  // Removes the dropped headers from a breadcrumb's data at any depth, so a
  // `headers` map inside it loses them too, not only a top-level key.
  Map<String, dynamic> _withoutDroppedHeaders(Map<String, dynamic> data) => {
    for (final MapEntry(:key, :value) in data.entries)
      if (!_droppedHeaders.contains(key.toLowerCase()))
        key: value is Map<String, dynamic>
            ? _withoutDroppedHeaders(value)
            : value,
  };

  /// Rebuilds the request, because its body and env have no setters.
  SentryRequest _scrubRequest(SentryRequest request) {
    final url = request.url;
    final queryString = request.queryString;
    return SentryRequest(
      url: url == null ? null : _redactUrl(url),
      method: request.method,
      queryString: queryString == null ? null : _redactQuery(queryString),
      fragment: _redactNullableText(request.fragment),
      headers: _scrubHeaders(request.headers),
    );
  }

  void _scrubContexts(Contexts contexts) {
    // SDK contexts (device, os, app, runtime, trace, ...) are typed and
    // collected by the SDK itself; only the fields below can hold personal
    // data. Everything else is custom and goes through the Redactor, keyed
    // so that a sensitive context name (for example `fcmToken`) is caught.
    final customKeys = contexts.keys
        .where((key) => !_sdkContextKeys.contains(key))
        .toList();
    for (final key in customKeys) {
      contexts[key] = _redactRawMap({key: contexts[key]})[key];
    }

    final device = contexts.device;
    if (device != null) {
      device.name = null;
      // The install id arrives as the unknown key `id` (SentryDevice has no
      // field for it) and its setter is internal, so the device is rebuilt
      // from its JSON without the identifiers.
      final json = device.toJson()
        ..remove(_deviceInstallIdKey)
        ..remove(_deviceUniqueIdentifierKey);
      contexts.device = SentryDevice.fromJson(json);
    }
    contexts.app?.deviceAppHash = null;

    final response = contexts.response;
    if (response != null) {
      contexts.response = SentryResponse(
        statusCode: response.statusCode,
        bodySize: response.bodySize,
      );
    }
  }

  Map<String, String> _scrubHeaders(Map<String, String> headers) {
    final kept = {
      for (final MapEntry(:key, :value) in headers.entries)
        if (!_droppedHeaders.contains(key.toLowerCase())) key: value,
    };
    return _redactTags(kept) ?? const {};
  }

  /// Redacts query values in [url] and then any sensitive text left in it.
  String _redactUrl(String url) {
    final uri = Uri.tryParse(url);
    final withoutQueryValues = uri == null
        ? url
        : _redactor.redactUri(uri).toString();
    return _redactor.redactText(withoutQueryValues);
  }

  String _redactQuery(String query) {
    if (query.isEmpty) return query;
    return _redactor.redactUri(Uri(query: query)).query;
  }

  String? _redactNullableText(String? text) =>
      text == null ? null : _redactor.redactText(text);

  List<dynamic>? _redactList(List<dynamic>? list) =>
      // Redactor maps a list to a list.
      list == null ? null : _redactor.redact(list) as List<dynamic>?;

  Map<String, dynamic> _redactMap(Map<String, dynamic> map) =>
      Map<String, dynamic>.from(_redactRawMap(map));

  Map<String, dynamic>? _redactNullableMap(Map<String, dynamic>? map) =>
      map == null ? null : _redactMap(map);

  Map<String, String>? _redactTags(Map<String, String>? tags) {
    if (tags == null) return null;
    final redacted = _redactRawMap(tags);
    return {
      for (final MapEntry(:key, :value) in redacted.entries) '$key': '$value',
    };
  }

  Map<Object?, Object?> _redactRawMap(Map<Object?, Object?> map) =>
      // `!` is safe: Redactor maps a non-null map to a non-null map.
      _redactor.redact(map)! as Map<Object?, Object?>;
}
