import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One scripted answer of a [FakeHttpClientAdapter].
///
/// By default the adapter answers with [statusCode], [headers] and [body]
/// (`null` sends an empty body). Set [throwType] to fail the request with a
/// `DioException` of that type instead, or [dropMidUpload] to fail it with a
/// connection error part-way through the upload.
class FakeResponse {
  /// A response with a raw [body].
  ///
  /// No `content-type` is set unless [headers] has one; use
  /// [FakeResponse.json] for a body dio should decode as JSON.
  const FakeResponse({
    this.statusCode = 200,
    this.headers = const {},
    this.body,
    this.bodyBytes,
    this.delay,
    this.throwType,
    this.dropMidUpload = false,
  });

  /// A response whose body is [json] encoded, with a JSON `content-type`.
  ///
  /// Pass a fixture's text through [FakeResponse.new] instead when the exact
  /// captured bytes matter.
  FakeResponse.json(
    Object? json, {
    this.statusCode = 200,
    Map<String, List<String>> headers = const {},
    this.delay,
  }) : body = jsonEncode(json),
       bodyBytes = null,
       headers = {...jsonHeaders, ...headers},
       throwType = null,
       dropMidUpload = false;

  /// The `content-type` header of a JSON response.
  static const Map<String, List<String>> jsonHeaders = {
    Headers.contentTypeHeader: ['application/json; charset=utf-8'],
  };

  /// The HTTP status code.
  final int statusCode;

  /// The response headers.
  final Map<String, List<String>> headers;

  /// The response body; `null` sends an empty body.
  final String? body;

  /// A raw binary body, for a file download whose bytes are not text. When
  /// set it is sent as it is and [body] is ignored.
  final Uint8List? bodyBytes;

  /// How long to wait, after the request body is consumed, before answering
  /// or throwing. A cancel cuts the wait short.
  final Duration? delay;

  /// When set, the request fails with
  /// `DioException(requestOptions: options, type: throwType)` instead of
  /// answering.
  final DioExceptionType? throwType;

  /// When true, the request fails with a `DioExceptionType.connectionError`
  /// once about half of the request body is consumed (see
  /// [FakeHttpClientAdapter]).
  final bool dropMidUpload;
}

/// A scripted [HttpClientAdapter] for tests: no real network.
///
/// Use it with a real `Dio` (`dio.httpClientAdapter = adapter`) so that
/// interceptors, transformers, timeouts and progress callbacks all run.
///
/// **Scripting.** Each request takes, in order of precedence:
/// 1. the response set with [onPath] for its path, which answers every
///    request to that path, or
/// 2. the next response from the FIFO queue filled by [enqueue].
///
/// Paths are matched on `options.uri.path`: the resolved URL's path with the
/// query string removed, compared exactly (case-sensitive). With a base URL of
/// `https://host` and a request to `/api/Data/files?sheetId=1`, the path is
/// `/api/Data/files`. A request with no scripted response throws a
/// [StateError], which dio wraps in a `DioExceptionType.unknown`.
///
/// **Recording.** Every request's [RequestOptions] is added to [requests]
/// before anything else happens, so tests can assert the path, headers,
/// timeouts and call count, and [requestBodies] holds the bytes received for
/// each one.
///
/// **Uploads.** A request body is consumed chunk by chunk, waiting
/// [chunkDelay] between chunks. dio reports upload progress once per chunk of
/// the request stream, as the adapter reads it. `MultipartFile.fromBytes`
/// yields the whole file as **one** chunk, so build upload tests with
/// `MultipartFile.fromStream` over smaller chunks (e.g. 64 KB, which is how
/// `MultipartFile.fromFile` reads a file) to get many progress events.
///
/// With [FakeResponse.dropMidUpload], the connection error is thrown once at
/// least half of the `content-length` bytes are consumed (after the first
/// chunk when the length is unknown), and before the body ends.
///
/// **Cancelling.** When `cancelFuture` completes, the adapter stops reading
/// the body, abandons any [FakeResponse.delay] and throws
/// `DioException(requestOptions: options, type: DioExceptionType.cancel)`
/// straight away.
///
/// **Order.** The body is consumed first, then [FakeResponse.delay] passes,
/// then [FakeResponse.throwType] is thrown or the response is returned.
///
/// **Timeouts.** dio 5 enforces `connectTimeout`, `sendTimeout` and
/// `receiveTimeout` inside the real `IOHttpClientAdapter`, not in `Dio`
/// itself, so this adapter never times out: a [FakeResponse.delay] longer
/// than a timeout just waits. Script timeouts with [FakeResponse.throwType]
/// (`connectionTimeout`, `sendTimeout`, `receiveTimeout`), and assert the
/// configured durations through [requests].
class FakeHttpClientAdapter implements HttpClientAdapter {
  /// Creates an adapter with nothing scripted.
  ///
  /// [chunkDelay] is the async gap after each request-body chunk; the default
  /// of zero still yields to the event loop, so progress callbacks and
  /// cancels can interleave with the upload.
  FakeHttpClientAdapter({this.chunkDelay = Duration.zero});

  /// The gap after each request-body chunk is read.
  final Duration chunkDelay;

  /// Every request received, in order.
  final List<RequestOptions> requests = [];

  /// The body bytes received for each entry of [requests] (empty when the
  /// request had no body, or only the part read before a drop or cancel).
  final List<Uint8List> requestBodies = [];

  final _queue = <FakeResponse>[];
  final _paths = <String, FakeResponse>{};

  /// Whether [close] has been called.
  bool get isClosed => _isClosed;
  bool _isClosed = false;

  /// The total number of request-body bytes received over all requests.
  int get bytesReceived =>
      requestBodies.fold(0, (total, body) => total + body.length);

  /// The number of queued responses not yet used.
  int get pendingResponses => _queue.length;

  /// Adds [response] to the end of the FIFO queue.
  void enqueue(FakeResponse response) => _queue.add(response);

  /// Adds each of [responses] to the end of the FIFO queue, in order.
  void enqueueAll(Iterable<FakeResponse> responses) => _queue.addAll(responses);

  /// Answers every request whose `options.uri.path` equals [path] with
  /// [response], ahead of the queue. Replaces any earlier response for
  /// [path].
  void onPath(String path, FakeResponse response) => _paths[path] = response;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    final index = requestBodies.length;
    requestBodies.add(Uint8List(0));

    final response =
        _paths[options.uri.path] ??
        (_queue.isEmpty ? null : _queue.removeAt(0));
    if (response == null) {
      return Future.error(
        StateError(
          'FakeHttpClientAdapter: no scripted response for '
          '${options.method} ${options.uri.path}',
        ),
      );
    }

    final cancel = _CancelSignal();
    final work = _respond(options, requestStream, response, cancel, index);
    if (cancelFuture == null) return work;

    final cancelled = cancelFuture.then<ResponseBody>((_) {
      cancel.fire();
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
      );
    });
    // Future.any keeps handlers on both futures, so whichever loses the race
    // cannot surface as an unhandled async error.
    return Future.any([work, cancelled]);
  }

  Future<ResponseBody> _respond(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    FakeResponse response,
    _CancelSignal cancel,
    int index,
  ) async {
    if (requestStream != null) {
      await _consume(options, requestStream, response, cancel, index);
    }
    final delay = response.delay;
    if (delay != null && !cancel.isFired) await cancel.wait(delay);
    if (cancel.isFired) {
      // The cancel future has already won the race; this result is ignored.
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
      );
    }

    final throwType = response.throwType;
    if (throwType != null) {
      throw DioException(requestOptions: options, type: throwType);
    }
    // A fresh, mutable copy: dio rewrites the response's header map.
    final headers = {
      for (final entry in response.headers.entries) entry.key: [...entry.value],
    };
    final bytes = response.bodyBytes;
    if (bytes != null) {
      return ResponseBody.fromBytes(
        bytes,
        response.statusCode,
        headers: headers,
      );
    }
    return ResponseBody.fromString(
      response.body ?? '',
      response.statusCode,
      headers: headers,
    );
  }

  Future<void> _consume(
    RequestOptions options,
    Stream<Uint8List> requestStream,
    FakeResponse response,
    _CancelSignal cancel,
    int index,
  ) async {
    final builder = BytesBuilder(copy: false);
    final length = int.tryParse(
      '${options.headers[Headers.contentLengthHeader] ?? ''}',
    );
    final dropAt = length == null ? 1 : (length / 2).ceil();
    try {
      await for (final chunk in requestStream) {
        if (cancel.isFired) break;
        builder.add(chunk);
        if (response.dropMidUpload && builder.length >= dropAt) {
          _throwDropped(options);
        }
        await Future<void>.delayed(chunkDelay);
      }
    } finally {
      requestBodies[index] = builder.toBytes();
    }
    // A body too short to reach the drop point still never completes.
    if (response.dropMidUpload && !cancel.isFired) _throwDropped(options);
  }

  Never _throwDropped(RequestOptions options) => throw DioException(
    requestOptions: options,
    type: DioExceptionType.connectionError,
    message: 'FakeHttpClientAdapter: connection dropped mid-upload',
  );

  @override
  void close({bool force = false}) => _isClosed = true;
}

/// Lets a pending delay end early once the request is cancelled.
class _CancelSignal {
  final _fired = Completer<void>();
  Timer? _timer;

  bool get isFired => _fired.isCompleted;

  void fire() {
    _timer?.cancel();
    if (!_fired.isCompleted) _fired.complete();
  }

  /// Waits for [duration], or less if [fire] is called first.
  Future<void> wait(Duration duration) {
    final done = Completer<void>();
    _timer = Timer(duration, done.complete);
    return Future.any([done.future, _fired.future]);
  }
}
