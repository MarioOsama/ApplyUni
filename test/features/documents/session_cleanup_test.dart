// What happens to the applications and documents features when the session
// ends, and when another account signs in (spec 007 US9, T064, FR-027).
//
// Real, top to bottom: the auth bloc and repository, the `UserDataCleaner`
// they call, both repositories, the upload store and the data sources, over
// the real API stack with a scripted adapter (the 401 that ends a session
// comes through the real interceptors). Fakes: the adapter (no network), the
// auth local data source (no secure storage), the picker's cache wipe (a
// plugin; the discarder deletes the temp files for real, in a temp dir) and,
// in one group, an upload that ignores its cancel token, to stand for a reply
// that arrives after the session ended.
import 'dart:async';
import 'dart:io';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/upload_progress.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/features/applications/data/datasources/applications_remote_data_source.dart';
import 'package:apply_uni_app/features/applications/data/repositories/applications_repository_impl.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/document_upload_store.dart';
import 'package:apply_uni_app/features/documents/data/models/uploaded_document_model.dart';
import 'package:apply_uni_app/features/documents/data/picked_file_discarder.dart';
import 'package:apply_uni_app/features/documents/data/repositories/documents_repository_impl.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../applications/applications_fixtures.dart';
import '../auth/auth_api_harness.dart';
import '../auth/auth_bloc_setup.dart';
import '../auth/auth_fixtures.dart';
import '../auth/auth_samples.dart';
import 'documents_fixtures.dart';

/// Counts the calls the session handler makes, and runs the real cleaner.
class _SpyCleaner extends UserDataCleaner {
  _SpyCleaner({required super.logger});

  int expired = 0;
  int signedOutCalls = 0;

  @override
  Future<void> sessionExpired() {
    expired++;
    return super.sessionExpired();
  }

  @override
  Future<void> signedOut() {
    signedOutCalls++;
    return super.signedOut();
  }
}

/// Deletes temp files for real; the picker cache wipe is only counted (it is
/// a plugin call).
class _TempFileDiscarder implements PickedFileDiscarder {
  int cacheWipes = 0;

  @override
  Future<void> discard(PickedFile file) async {
    final f = File(file.path);
    if (f.existsSync()) f.deleteSync();
  }

  @override
  Future<void> clearPickerCache() async => cacheWipes++;
}

/// An upload whose reply the test decides, and that ignores its cancel
/// token: a reply that outlives the session that sent it.
class _HoldingDocumentsRemote extends DocumentsRemoteDataSource {
  // The super formal is positional; the base class names it with a leading
  // underscore, which a subclass can't repeat.
  // ignore: matching_super_parameters
  _HoldingDocumentsRemote(super.client);

  final List<Completer<UploadedDocumentModel>> held = [];

  @override
  Future<UploadedDocumentModel> upload({
    required DocumentType type,
    required PickedFile file,
    void Function(UploadProgress progress)? onProgress,
    CancelToken? cancelToken,
  }) {
    final reply = Completer<UploadedDocumentModel>();
    held.add(reply);
    return reply.future;
  }
}

const _tokenA = 'token-of-account-a';
const _tokenB = 'token-of-account-b';

void main() {
  late AuthApiHarness api;
  late MockAuthLocalDataSource local;
  late _SpyCleaner cleaner;
  late ApplicationsRepositoryImpl applications;
  late DocumentsRepositoryImpl documents;
  late DocumentUploadStore store;
  late _TempFileDiscarder discarder;
  late AuthBloc authBloc;
  late Directory tempDir;
  late String token;
  late Session session;
  late MockAppLogger logger;
  late List<String> warnings;

  /// Wires everything. [hold] swaps the upload for one the test answers.
  Future<_HoldingDocumentsRemote?> wire({bool hold = false}) async {
    api = AuthApiHarness();
    addTearDown(api.dispose);
    token = _tokenA;
    session = sampleSession;
    when(api.secureStorage.readToken).thenAnswer((_) async => token);
    logger = MockAppLogger();
    warnings = [];
    when(() => logger.warning(any())).thenAnswer(
      (i) => warnings.add(i.positionalArguments.single as String),
    );

    local = MockAuthLocalDataSource();
    when(local.readSession).thenAnswer((_) async => session);
    when(local.clearSession).thenAnswer((_) async {});
    when(local.clearEverything).thenAnswer((_) async {});
    when(() => local.writeExpiredMarker(any())).thenAnswer((_) async {});
    when(local.readExpiredMarker).thenAnswer((_) async => null);
    when(local.deleteExpiredMarker).thenAnswer((_) async {});

    cleaner = _SpyCleaner(logger: logger);
    final notifier = ApplicationsChangedNotifier();
    addTearDown(notifier.dispose);
    applications = ApplicationsRepositoryImpl(
      remote: ApplicationsRemoteDataSource(api.client),
      notifier: notifier,
      logger: logger,
    );
    addTearDown(applications.dispose);
    documents = DocumentsRepositoryImpl(
      remote: DocumentsRemoteDataSource(api.client),
      logger: logger,
    );
    discarder = _TempFileDiscarder();
    final holding = hold ? _HoldingDocumentsRemote(api.client) : null;
    store = DocumentUploadStore(
      remote: holding ?? DocumentsRemoteDataSource(api.client),
      repository: documents,
      discarder: discarder,
      connectivity: api.connectivity,
      logger: logger,
    );
    // The order of app/di: applications, documents, the store.
    cleaner
      ..register(applications)
      ..register(documents)
      ..register(store);

    final authRepository = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(api.client),
      local: local,
      sessionExpiredNotifier: api.sessionExpired,
      logger: logger,
      now: () => DateTime.utc(2026, 11, 26),
      userDataCleaner: cleaner,
    );
    authBloc = testAuthBloc(
      const AuthState.authenticated(student: sampleStudent),
      repository: authRepository,
    );
    addTearDown(authBloc.close);

    tempDir = Directory.systemTemp.createTempSync('session_cleanup_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    api.adapter
      ..onPath(
        ApiEndpoints.applicationMine,
        applicationsResponse('mine_three_200'),
      )
      ..onPath(
        ApiEndpoints.documentsMine,
        documentsResponse('mine_complete_200'),
      );
    return holding;
  }

  /// A temp file with made-up content, as the picker leaves one.
  PickedFile tempFile(String name) {
    final file = File('${tempDir.path}/$name')..writeAsStringSync('sample');
    return PickedFile(
      name: name,
      lengthInBytes: 6,
      kind: FileKind.jpg,
      path: file.path,
    );
  }

  int hits(String path) =>
      api.adapter.requests.where((r) => r.uri.path == path).length;

  Future<void> settle() => pumpEventQueue(times: 200);

  /// The auth bloc's end of the session, once the cleaner has run.
  Future<void> sessionEnded() => authBloc.stream
      .firstWhere((s) => s is Unauthenticated)
      .timeout(const Duration(seconds: 5));

  /// The jobs the store reports, from now on.
  List<Map<DocumentType, UploadJob>> watchJobs() {
    final seen = <Map<DocumentType, UploadJob>>[];
    final subscription = store.jobs.listen(seen.add);
    addTearDown(subscription.cancel);
    return seen;
  }

  List<int> ids(Either<Failure, List<ApplicationSummary>> result) => result
      .getOrElse((_) => fail('the applications were not read'))
      .map((a) => a.id)
      .toList();

  DocumentsStatus status(Either<Failure, DocumentsStatus> result) =>
      result.getOrElse((_) => fail('the status was not read'));

  /// A student on the screens: both copies filled, an upload in flight.
  Future<File> primeWithUploadInFlight() async {
    api.adapter.onPath(
      ApiEndpoints.documentsUpload,
      documentsResponse(
        'upload_passport_200',
        delay: const Duration(seconds: 30),
      ),
    );
    expect(ids(await applications.getApplications()), [8, 7, 6]);
    expect(status(await documents.getStatus()).complete, isTrue);
    final file = tempFile('passport-sample.jpg');
    expect(
      await store.start(DocumentType.passport, file),
      UploadStartResult.started,
    );
    await settle();
    expect(hits(ApiEndpoints.documentsUpload), 1);
    expect(File(file.path).existsSync(), isTrue);
    return File(file.path);
  }

  group('the session expires during an upload', () {
    test("another request's 401: the job is cancelled, its temp file deleted "
        'and both copies dropped, and spec 003 ran', () async {
      await wire();
      final file = await primeWithUploadInFlight();
      final jobs = watchJobs();
      await settle();
      expect(jobs.last.keys, [DocumentType.passport]);

      // The list's reload meets the expiry, as a pull to refresh would.
      api.adapter.onPath(
        ApiEndpoints.applicationMine,
        applicationsResponse('application_no_token_401'),
      );
      final refreshed = await applications.getApplications(refresh: true);
      expect(refreshed.isLeft(), isTrue);
      await sessionEnded();

      // The hook the session handler calls: the expiry one, not sign-out.
      expect(cleaner.expired, 1);
      expect(cleaner.signedOutCalls, 0);
      verify(() => local.writeExpiredMarker(any())).called(1);
      verify(local.clearSession).called(1);
      verifyNever(local.clearEverything);
      expect(
        (authBloc.state as Unauthenticated).reason,
        UnauthReason.expired,
      );

      // The job stopped: its token is cancelled, it left the store, its
      // temp file is gone and the picker's cache was wiped.
      final upload = api.adapter.requests.singleWhere(
        (r) => r.uri.path == ApiEndpoints.documentsUpload,
      );
      expect(upload.cancelToken!.isCancelled, isTrue);
      expect(jobs.last, isEmpty);
      expect(file.existsSync(), isFalse);
      expect(discarder.cacheWipes, greaterThanOrEqualTo(1));

      // Both copies were dropped: the next reads ask the server again.
      final appsBefore = hits(ApiEndpoints.applicationMine);
      api.adapter.onPath(
        ApiEndpoints.applicationMine,
        applicationsResponse('mine_one_200'),
      );
      expect(ids(await applications.getApplications()), [25]);
      expect(hits(ApiEndpoints.applicationMine), appsBefore + 1);
      expect(status(await documents.getStatus()).complete, isTrue);
      expect(hits(ApiEndpoints.documentsMine), 2);
    });

    test("the upload's own 401: the job leaves with no failed row, its file "
        'is deleted and the session ends', () async {
      await wire();
      api.adapter.onPath(
        ApiEndpoints.documentsUpload,
        documentsResponse('upload_no_token_401'),
      );
      final jobs = watchJobs();
      final file = tempFile('attachment-sample.pdf');

      await store.start(DocumentType.attachment, file);
      await sessionEnded();
      await settle();

      expect(cleaner.expired, 1);
      expect(
        jobs.expand((snapshot) => snapshot.values).map((j) => j.state),
        everyElement(isNot(isA<UploadJobFailed>())),
        reason: 'an expiry is never shown as an upload error',
      );
      expect(jobs.last, isEmpty);
      expect(File(file.path).existsSync(), isFalse);
      expect(warnings, contains('attachment upload ended: session expired'));
    });
  });

  group('signing out', () {
    test('clears the applications copy, the documents copy and the upload '
        'store; the next reads ask the server again', () async {
      await wire();
      final file = await primeWithUploadInFlight();
      final jobs = watchJobs();
      api.adapter.enqueue(authFakeResponse('logout_with_token_302'));

      authBloc.add(const AuthEvent.signOutRequested());
      await sessionEnded();
      await settle();

      expect(cleaner.signedOutCalls, 1);
      expect(cleaner.expired, 0);
      verify(local.clearEverything).called(1);
      expect(jobs.last, isEmpty);
      expect(file.existsSync(), isFalse);
      expect(
        api.adapter.requests
            .singleWhere((r) => r.uri.path == ApiEndpoints.documentsUpload)
            .cancelToken!
            .isCancelled,
        isTrue,
      );
      // A listener that comes later starts from nothing.
      expect(await store.jobs.first, isEmpty);

      expect(ids(await applications.getApplications()), [8, 7, 6]);
      expect(status(await documents.getStatus()).complete, isTrue);
      expect(hits(ApiEndpoints.applicationMine), 2);
      expect(hits(ApiEndpoints.documentsMine), 2);
    });
  });

  group('another account signs in', () {
    /// The server now answers for account B, and B signs in.
    Future<void> switchToB() async {
      token = _tokenB;
      session = Session(
        token: _tokenB,
        userId: '00000000-0000-0000-0000-000000000002',
        expiresAt: sampleExpiresAt,
        student: sampleStudent,
      );
      api.adapter
        ..onPath(
          ApiEndpoints.applicationMine,
          applicationsResponse('mine_one_200'),
        )
        ..onPath(
          ApiEndpoints.documentsMine,
          documentsResponse('mine_empty_200'),
        );
      authBloc.add(AuthEvent.signedIn(session));
      await authBloc.stream.firstWhere((s) => s is Authenticated);
    }

    Future<void> signOutOfA() async {
      api.adapter.enqueue(authFakeResponse('logout_with_token_302'));
      authBloc.add(const AuthEvent.signOutRequested());
      await sessionEnded();
    }

    test(
      'an answer to the old session that lands after sign-out is not '
      'kept: no request is newer, so the generation is what drops it',
      () async {
        await wire();
        api.adapter
          ..onPath(
            ApiEndpoints.applicationMine,
            applicationsResponse(
              'mine_three_200',
              delay: const Duration(milliseconds: 150),
            ),
          )
          ..onPath(
            ApiEndpoints.documentsMine,
            documentsResponse(
              'mine_complete_200',
              delay: const Duration(milliseconds: 150),
            ),
          );
        final changes = <DocumentsStatus>[];
        final listening = documents.statusChanges.listen(changes.add);
        addTearDown(listening.cancel);

        // A's reads are in flight when A signs out.
        final lateApps = applications.getApplications();
        final lateDocs = documents.getStatus();
        await settle();
        await signOutOfA();
        await Future.wait([lateApps, lateDocs]);

        // B signs in; nothing of A's was kept, so B's reads go to the server.
        await switchToB();
        expect(ids(await applications.getApplications()), [25]);
        expect(status(await documents.getStatus()).complete, isFalse);
        expect(hits(ApiEndpoints.applicationMine), 2);
        expect(hits(ApiEndpoints.documentsMine), 2);
        await settle();
        // The status stream never carried A's documents.
        expect(changes.map((s) => s.complete), [false]);
      },
    );

    test("an old request that is slower than the new account's does not "
        'overwrite it', () async {
      await wire();
      api.adapter
        ..onPath(
          ApiEndpoints.applicationMine,
          applicationsResponse(
            'mine_three_200',
            delay: const Duration(milliseconds: 150),
          ),
        )
        ..onPath(
          ApiEndpoints.documentsMine,
          documentsResponse(
            'mine_complete_200',
            delay: const Duration(milliseconds: 150),
          ),
        );
      final lateApps = applications.getApplications();
      final lateDocs = documents.getStatus();
      await settle();
      await signOutOfA();
      await switchToB();

      // B's answers come first (no delay now), then A's late ones.
      expect(ids(await applications.getApplications()), [25]);
      expect(status(await documents.getStatus()).complete, isFalse);
      await Future.wait([lateApps, lateDocs]);

      // Still B's, from the copy: no third request.
      expect(ids(await applications.getApplications()), [25]);
      expect(status(await documents.getStatus()).complete, isFalse);
      expect(hits(ApiEndpoints.applicationMine), 2);
      expect(hits(ApiEndpoints.documentsMine), 2);
    });

    test("A's upload reply that comes after sign-out starts no reload and "
        "leaves B's own upload alone", () async {
      final holding = (await wire(hold: true))!;
      final fileA = tempFile('passport-of-a.jpg');
      await store.start(DocumentType.passport, fileA);
      await settle();
      expect(holding.held, hasLength(1));

      await signOutOfA();
      expect(File(fileA.path).existsSync(), isFalse);
      await switchToB();

      // B starts a passport upload of their own.
      final jobs = watchJobs();
      final fileB = tempFile('passport-of-b.jpg');
      await store.start(DocumentType.passport, fileB);
      await settle();
      expect(holding.held, hasLength(2));
      expect(jobs.last.keys, [DocumentType.passport]);

      // A's reply arrives late: B's job is untouched, nothing is reloaded.
      holding.held.first.complete(
        UploadedDocumentModel(type: DocumentType.passport.wireValue),
      );
      await settle();
      expect(
        jobs.last[DocumentType.passport]?.state,
        isA<UploadJobUploading>(),
      );
      expect(File(fileB.path).existsSync(), isTrue);
      expect(hits(ApiEndpoints.documentsMine), 0);

      // B's own reply is the one that reloads and ends the job.
      holding.held.last.complete(
        UploadedDocumentModel(type: DocumentType.passport.wireValue),
      );
      await settle();
      expect(jobs.last, isEmpty);
      expect(File(fileB.path).existsSync(), isFalse);
      expect(hits(ApiEndpoints.documentsMine), 1);
      expect(status(await documents.getStatus()).complete, isFalse);
    });

    test('no upload of the old account reaches the new one', () async {
      await wire();
      await primeWithUploadInFlight();
      await signOutOfA();
      await switchToB();

      expect(await store.jobs.first, isEmpty);
      expect(ids(await applications.getApplications()), [25]);
      expect(status(await documents.getStatus()).passport, isNull);
    });
  });
}
