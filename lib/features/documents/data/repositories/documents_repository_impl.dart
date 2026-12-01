import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/file_inspector.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The [DocumentsRepository] over the `Documents` endpoints (spec 007,
/// contracts/applications-documents-api.md).
///
/// One copy of the status is kept in memory per session. It is the
/// student's personal data, so it is dropped on sign-out and on expiry. A
/// delete takes the file out of the copy, and a 404 on a delete or a
/// download refreshes it.
/// A failed load is not kept: the next call asks again. Nothing here
/// throws, and only exception types are logged: never a file name.
class DocumentsRepositoryImpl implements DocumentsRepository, UserDataScope {
  /// Creates the repository.
  DocumentsRepositoryImpl({
    required DocumentsRemoteDataSource remote,
    required AppLogger logger,
  }) : _remote = remote,
       _logger = logger;

  final DocumentsRemoteDataSource _remote;
  final AppLogger _logger;
  final StreamController<DocumentsStatus> _changes =
      StreamController<DocumentsStatus>.broadcast();

  DocumentsStatus? _cached;
  Future<Either<Failure, DocumentsStatus>>? _inFlight;

  // Bumped when the student leaves: an answer to a request made before is
  // not kept, so one student's documents never reach the next.
  int _generation = 0;

  // Bumped by every request: when answers arrive out of order, only the
  // latest request's answer is kept.
  int _requests = 0;

  @override
  Stream<DocumentsStatus> get statusChanges => _changes.stream;

  @override
  Future<Either<Failure, DocumentsStatus>> getStatus({bool refresh = false}) {
    if (!refresh) {
      final cached = _cached;
      if (cached != null) return Future.value(Right(cached));
      // Concurrent plain reads (Profile row and Review, say) share a request.
      final inFlight = _inFlight;
      if (inFlight != null) return inFlight;
    }
    return _inFlight = _load();
  }

  Future<Either<Failure, DocumentsStatus>> _load() async {
    final generation = _generation;
    final request = ++_requests;
    final result = await _fetch();
    final isLatest = generation == _generation && request == _requests;
    if (isLatest) {
      _inFlight = null;
      result.map((status) {
        _cached = status;
        if (!_changes.isClosed) _changes.add(status);
      });
    }
    return result;
  }

  Future<Either<Failure, DocumentsStatus>> _fetch() async {
    try {
      final mine = await _remote.getMine();
      if (mine.completeDisagrees) {
        // The server's value wins (research R3); counts only, no names.
        _logger.warning(
          'Documents/mine: complete=${mine.complete} disagrees with '
          '${mine.filledSlots} filled slots',
        );
      }
      return Right(mine.toEntity());
    } on Object catch (e) {
      _logger.warning('Documents status failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  // Nothing is kept: the bytes go straight to the caller and are never
  // logged, only the exception type is. A 404 means the file is gone (a
  // delete from another phone, say), so the copy is refreshed before the
  // failure goes back.
  @override
  Future<Either<Failure, DocumentContent>> fetchContent(int id) async {
    try {
      final bytes = await _remote.getContent(id);
      return Right(DocumentContent(kind: _kindOf(bytes), bytes: bytes));
    } on Object catch (e) {
      _logger.warning('Document content failed: ${e.runtimeType}');
      if (_isNotFound(e)) await getStatus(refresh: true);
      return Left(_failureOf(e));
    }
  }

  // The kind comes from the bytes' first bytes, never from a name (R6).
  // Convertible images (HEIC, WebP) can't be shown here, so they are
  // unknown too, and so are empty bytes.
  static FileKind _kindOf(Uint8List bytes) {
    final head = Uint8List.sublistView(
      bytes,
      0,
      math.min(bytes.length, fileHeadBytes),
    );
    return switch (detectKind(head)) {
      DetectedKind.pdf => FileKind.pdf,
      DetectedKind.jpg => FileKind.jpg,
      DetectedKind.png => FileKind.png,
      DetectedKind.convertible ||
      DetectedKind.empty ||
      DetectedKind.unsupported => FileKind.unknown,
    };
  }

  // A 404 says the file is already gone (deleted on another phone, or never
  // this student's), which is what the student wanted: the copy is refreshed
  // and the call succeeds. If that refresh fails, the file still leaves the
  // copy by hand.
  @override
  Future<Either<Failure, Unit>> deleteDocument(int id) async {
    final generation = _generation;
    try {
      await _remote.delete(id);
    } on Object catch (e) {
      if (!_isNotFound(e)) {
        _logger.warning('Document delete failed: ${e.runtimeType}');
        return Left(_failureOf(e));
      }
      _logger.warning('Document delete: the file was already gone');
      final refreshed = await getStatus(refresh: true);
      if (refreshed.isRight()) return const Right(unit);
    }
    _dropFromCopy(id, generation);
    return const Right(unit);
  }

  // The file leaves the copy and the listeners hear the status without it.
  // Skipped when the student left meanwhile, so nothing of theirs reaches
  // the next one. Taking a new request number makes a load that began
  // before the delete drop its answer, which may still list the file.
  void _dropFromCopy(int id, int generation) {
    final cached = _cached;
    if (cached == null || generation != _generation) return;
    _requests++;
    _inFlight = null;
    final passport = cached.passport?.id == id ? null : cached.passport;
    final attachments = [
      for (final attachment in cached.attachments)
        if (attachment.id != id) attachment,
    ];
    final status = DocumentsStatus(
      passport: passport,
      attachments: attachments,
      maxAttachments: cached.maxAttachments,
      // Deleting never completes a set, and the server's word stays unless
      // the delete took the passport or the last attachment away.
      complete: cached.complete && passport != null && attachments.isNotEmpty,
    );
    _cached = status;
    if (!_changes.isClosed) _changes.add(status);
  }

  @override
  Future<void> onSignedOut() async => _clear();

  @override
  Future<void> onSessionExpired() async => _clear();

  void _clear() {
    _generation++;
    _cached = null;
    _inFlight = null;
  }

  static bool _isNotFound(Object e) =>
      e is ServerException && e.statusCode == 404;

  static Failure _failureOf(Object e) => switch (e) {
    // Nothing passes a cancel token to this call; treated as unknown rather
    // than let the mapper throw.
    RequestCancelledException() => const Failure.unknown(),
    AppException() => mapExceptionToFailure(e),
    _ => const Failure.unknown(),
  };
}
