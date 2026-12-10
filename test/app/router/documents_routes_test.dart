// My documents' route and Profile's row on the app's real router (spec 007
// US4, T037; contracts/routing-and-slots.md §2): `/documents` over the tab
// bar, account-only, opened by the Profile row, which follows what My
// documents reads. Use cases are mocked: no real network.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/cancel_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/discard_picked_file_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/dismiss_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_document_content_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/pick_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/retry_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/start_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/document_preview_page.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_entry_row.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart' show SnackBar;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_applications.dart';
import '../../helpers/pump_app.dart';

class _MockGetStatus extends Mock implements GetDocumentsStatusUseCase {}

class _MockWatchUploads extends Mock implements WatchUploadsUseCase {}

class _MockPick extends Mock implements PickDocumentUseCase {}

class _MockDiscard extends Mock implements DiscardPickedFileUseCase {}

class _MockStart extends Mock implements StartUploadUseCase {}

class _MockRetry extends Mock implements RetryUploadUseCase {}

class _MockCancel extends Mock implements CancelUploadUseCase {}

class _MockDismiss extends Mock implements DismissUploadUseCase {}

class _MockDelete extends Mock implements DeleteDocumentUseCase {}

class _MockWatchStatus extends Mock implements WatchDocumentsStatusUseCase {}

class _MockSettings extends Mock implements AppSettingsOpener {}

class _MockGetContent extends Mock implements GetDocumentContentUseCase {}

class _MockPrivacy extends Mock implements ScreenPrivacy {}

// A 1 x 1 PNG, so the preview's image decodes.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const DocumentsStatus _none = DocumentsStatus(complete: false);
const DocumentsStatus _both = DocumentsStatus(
  complete: true,
  passport: StoredDocument(
    id: 1,
    type: DocumentType.passport,
    fileName: 'passport.jpg',
    kind: FileKind.jpg,
  ),
  attachments: [
    StoredDocument(
      id: 2,
      type: DocumentType.attachment,
      fileName: 'transcript.pdf',
      kind: FileKind.pdf,
    ),
  ],
);

const DocumentsStatus _onlyPassport = DocumentsStatus(
  complete: false,
  passport: StoredDocument(
    id: 1,
    type: DocumentType.passport,
    fileName: 'passport.jpg',
    kind: FileKind.jpg,
  ),
);
const DocumentsStatus _onlyAttachment = DocumentsStatus(
  complete: false,
  attachments: [
    StoredDocument(
      id: 2,
      type: DocumentType.attachment,
      fileName: 'transcript.pdf',
      kind: FileKind.pdf,
    ),
  ],
);

// The student's three attachments, for the previews that pick one of several.
const DocumentsStatus _three = DocumentsStatus(
  complete: true,
  passport: StoredDocument(
    id: 1,
    type: DocumentType.passport,
    fileName: 'passport.jpg',
    kind: FileKind.jpg,
  ),
  attachments: [
    StoredDocument(
      id: 11,
      type: DocumentType.attachment,
      fileName: 'first.pdf',
      kind: FileKind.pdf,
    ),
    StoredDocument(
      id: 12,
      type: DocumentType.attachment,
      fileName: 'second.pdf',
      kind: FileKind.pdf,
    ),
    StoredDocument(
      id: 13,
      type: DocumentType.attachment,
      fileName: 'third.pdf',
      kind: FileKind.pdf,
    ),
  ],
);

// Ten attachments: the most the server allows.
final DocumentsStatus _ten = DocumentsStatus(
  complete: true,
  passport: _both.passport,
  attachments: [
    for (var i = 0; i < 10; i++)
      StoredDocument(
        id: 100 + i,
        type: DocumentType.attachment,
        fileName: 'file-$i.pdf',
        kind: FileKind.pdf,
      ),
  ],
);

void main() {
  late AuthBloc authBloc;
  late GoRouter router;
  late _MockGetStatus getStatus;
  late _MockWatchStatus watchStatus;
  late StreamController<DocumentsStatus> statusChanges;
  late int summaryCubitsMade;
  late StreamController<List<UploadJob>> uploadChanges;
  late _MockGetContent getContent;
  late _MockPrivacy privacy;
  late _MockDelete deleteDocument;
  late MockGetConnectivityStatusUseCase getConnectivity;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetDocumentsStatusParams());
    registerFallbackValue(DocumentType.passport);
  });

  setUp(() {
    registerFakeProfile();
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    // Tabs the tests pass through.
    registerNoApplications();

    // One repository's worth of streams, shared by both cubits, as the real
    // repository's broadcast stream is.
    statusChanges = StreamController<DocumentsStatus>.broadcast();
    addTearDown(statusChanges.close);
    getStatus = _MockGetStatus();
    when(() => getStatus(any())).thenAnswer((_) async => const Right(_both));
    watchStatus = _MockWatchStatus();
    when(() => watchStatus(any())).thenAnswer((_) => statusChanges.stream);
    // No upload in flight until a test adds one.
    uploadChanges = StreamController<List<UploadJob>>.broadcast();
    addTearDown(uploadChanges.close);
    final watchUploads = _MockWatchUploads();
    Stream<List<UploadJob>> uploadsThenChanges() async* {
      yield const <UploadJob>[];
      yield* uploadChanges.stream;
    }

    when(() => watchUploads(any())).thenAnswer((_) => uploadsThenChanges());
    final watchConnectivity = MockWatchConnectivityUseCase();
    when(
      () => watchConnectivity(any()),
    ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));

    // A delete that works: the repository reports the status without the
    // file on its stream, which both cubits follow.
    deleteDocument = _MockDelete();
    when(() => deleteDocument(any())).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as int;
      statusChanges.add(id == 1 ? _onlyAttachment : _onlyPassport);
      return const Right(unit);
    });

    sl
      ..registerLazySingleton<AppSettingsOpener>(_MockSettings.new)
      ..registerFactory<DocumentsCubit>(
        () => DocumentsCubit(
          getStatus: getStatus,
          watchStatus: watchStatus,
          watchUploads: watchUploads,
          retryUpload: _MockRetry(),
          cancelUpload: _MockCancel(),
          dismissUpload: _MockDismiss(),
          deleteDocument: deleteDocument,
          watchConnectivity: watchConnectivity,
          getConnectivity: getConnectivity,
        ),
      )
      ..registerFactory<UploadFlowCubit>(
        () => UploadFlowCubit(
          pickDocument: _MockPick(),
          startUpload: _MockStart(),
          discardPickedFile: _MockDiscard(),
        ),
      );
    summaryCubitsMade = 0;
    sl.registerFactory<DocumentsSummaryCubit>(() {
      summaryCubitsMade++;
      return DocumentsSummaryCubit(
        getStatus: getStatus,
        watchStatus: watchStatus,
      );
    });
    // The preview: an image for every slot, and a screen privacy that only
    // records what it is asked.
    getContent = _MockGetContent();
    when(() => getContent(any())).thenAnswer(
      (_) async => Right(DocumentContent(kind: FileKind.png, bytes: _png)),
    );
    privacy = _MockPrivacy();
    when(() => privacy.enable()).thenAnswer((_) async {});
    when(() => privacy.disable()).thenAnswer((_) async {});
    when(() => privacy.captured).thenAnswer((_) => const Stream<bool>.empty());
    sl.registerFactory<DocumentPreviewCubit>(
      () => DocumentPreviewCubit(
        getStatus: getStatus,
        getContent: getContent,
        deleteDocument: deleteDocument,
        getConnectivity: getConnectivity,
        screenPrivacy: privacy,
      ),
    );
    registerFakeSignIn(sl);
  });

  tearDown(sl.reset);

  Future<void> pumpRouter(
    WidgetTester tester, {
    AuthState initial = const AuthState.authenticated(student: sampleStudent),
  }) async {
    authBloc = testAuthBloc(initial);
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    router = AppRouter.create(
      flavor: Flavor.prod,
      errorReporter: const NoopErrorReporter(),
      guards: [
        AuthGuard(
          authState: () => authBloc.state,
          onboarding: OnboardingStatus(seen: true),
          isDevFlavor: false,
        ),
      ],
      refreshListenable: refresh,
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
  }

  String uri() => router.routerDelegate.currentConfiguration.uri.toString();

  // A pushed page doesn't change `uri`, only the last matched route.
  String top() =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  Finder row() => find.ancestor(
    of: find.text(isolate(_en.documentsTitle)),
    matching: find.byType(AppListRow),
  );

  test('My documents is account-only, and the pattern builds', () {
    expect(accessOf(AppRoutes.documentsPath), RouteAccess.accountOnly);
    expect(
      accessOf(AppRoutes.documentPreviewPath(18)),
      RouteAccess.accountOnly,
    );
    expect(AppRoutes.documentPreviewPath(18), '/documents/18');
    expect(AppRoutes.documentsPath, '/documents');
  });

  testWidgets('/documents opens D.1 over the tabs, and loads it once', (
    tester,
  ) async {
    await pumpRouter(tester);
    await go(tester, '/documents');

    expect(find.byType(DocumentsPage), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
    expect(uri(), '/documents');
    verify(() => getStatus(any())).called(1);
    expect(find.text(_en.documentsPassport), findsOneWidget);
    expect(find.text(_en.documentsPrivacyNote), findsOneWidget);
    expect(find.text(_en.documentsUpload), findsOneWidget);
  });

  testWidgets('the Profile row opens it, and back returns to Profile with '
      'the tab bar', (tester) async {
    await pumpRouter(tester);
    await go(tester, AppRoutes.profilePath);
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.byType(DocumentsEntryRow), findsOneWidget);

    await tester.tap(row());
    await tester.pumpAndSettle();
    expect(top(), '/documents');
    expect(find.byType(DocumentsPage), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);

    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(top(), AppRoutes.profilePath);
    expect(find.byType(DocumentsPage), findsNothing);
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.byType(AppTabBar), findsOneWidget);
  });

  testWidgets('the row reads the status once, and says what is missing', (
    tester,
  ) async {
    when(
      () => getStatus(any()),
    ).thenAnswer((_) async => const Right(DocumentsStatus(complete: false)));
    await pumpRouter(tester);
    await go(tester, AppRoutes.profilePath);

    expect(summaryCubitsMade, 1);
    verify(() => getStatus(any())).called(1);
    expect(find.text(_en.documentsSummaryNone), findsOneWidget);
  });

  testWidgets('the row follows a status My documents reads', (tester) async {
    // The row's own read finds nothing; My documents then reads both and
    // the repository reports it on its stream.
    var calls = 0;
    when(() => getStatus(any())).thenAnswer((_) async {
      calls++;
      if (calls == 1) return const Right(_none);
      scheduleMicrotask(() => statusChanges.add(_both));
      return const Right(_both);
    });
    await pumpRouter(tester);
    await go(tester, AppRoutes.profilePath);
    expect(find.text(_en.documentsSummaryNone), findsOneWidget);

    await tester.tap(row());
    await tester.pumpAndSettle();
    expect(find.byType(DocumentsPage), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
    expect(
      find.text(_en.documentsSummaryPassportAttachments(1)),
      findsOneWidget,
    );
    expect(find.text(_en.documentsSummaryNone), findsNothing);
    // Coming back asked nothing more: the row held its cubit.
    expect(calls, 2);
  });

  testWidgets('a failed read leaves the row with its title alone', (
    tester,
  ) async {
    when(
      () => getStatus(any()),
    ).thenAnswer((_) async => const Left(Failure.network()));
    await pumpRouter(tester);
    await go(tester, AppRoutes.profilePath);

    expect(row(), findsOneWidget);
    expect(tester.widget<AppListRow>(row()).subtitle, isNull);
  });

  testWidgets('a guest opening /documents lands on Sign in, with where from', (
    tester,
  ) async {
    await pumpRouter(tester, initial: const AuthState.guest());
    await go(tester, '/documents');

    expect(find.byType(DocumentsPage), findsNothing);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(uri(), '/sign-in?from=%2Fdocuments');
    verifyNever(() => getStatus(any()));
  });

  testWidgets("a guest's Profile has no row, and no summary cubit is made", (
    tester,
  ) async {
    await pumpRouter(tester, initial: const AuthState.guest());
    await go(tester, AppRoutes.profilePath);

    expect(find.byType(GuestSettingsPage), findsOneWidget);
    expect(find.byType(DocumentsEntryRow), findsNothing);
    expect(find.text(_en.documentsTitle), findsNothing);
    expect(summaryCubitsMade, 0);
    verifyNever(() => getStatus(any()));
  });

  testWidgets('Upload opens D.2 with both types; a dismissed sheet returns '
      'to idle, so Upload opens it again', (tester) async {
    await pumpRouter(tester);
    await go(tester, '/documents');

    await tester.tap(find.text(_en.documentsUpload));
    await tester.pumpAndSettle();
    expect(find.text(_en.documentsPickTypeTitle), findsOneWidget);
    expect(find.text(_en.documentsPassportHint), findsOneWidget);
    expect(find.text(_en.documentsAttachmentHint), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(_en.actionClose));
    await tester.pumpAndSettle();
    expect(find.text(_en.documentsPickTypeTitle), findsNothing);

    await tester.tap(find.text(_en.documentsUpload));
    await tester.pumpAndSettle();
    expect(find.text(_en.documentsPickTypeTitle), findsOneWidget);
  });

  testWidgets('D.2 disables a type with an upload under way, not a failed '
      'one', (tester) async {
    await pumpRouter(tester);
    await go(tester, '/documents');
    uploadChanges.add([
      const UploadJob(
        id: 1,
        type: DocumentType.passport,
        fileName: 'new-passport.jpg',
        state: UploadJobUploading(),
        progress: 0.5,
      ),
      const UploadJob(
        id: 2,
        type: DocumentType.attachment,
        fileName: 'new.pdf',
        state: UploadJobFailed(UploadFailure.network),
      ),
    ]);
    await tester.pumpAndSettle();

    await tester.tap(find.text(_en.documentsUpload));
    await tester.pumpAndSettle();

    // The passport row says "Uploading…" under its name; the failed
    // attachment still shows its hint.
    final sheet = find.byType(AppPickerSheet<DocumentType>);
    expect(
      find.descendant(of: sheet, matching: find.text(_en.documentsUploading)),
      findsOneWidget,
    );
    expect(find.text(_en.documentsAttachmentHint), findsOneWidget);
  });

  testWidgets('D.2 disables Attachment at the limit with its note, and the '
      'passport still works', (tester) async {
    when(() => getStatus(any())).thenAnswer((_) async => Right(_ten));
    await pumpRouter(tester);
    await go(tester, '/documents');

    await tester.tap(find.text(_en.documentsUpload));
    await tester.pumpAndSettle();

    expect(find.text(_en.documentsAttachmentLimitNote(10)), findsOneWidget);
    expect(find.text(_en.documentsAttachmentHint), findsNothing);
    expect(find.text(_en.documentsUploading), findsNothing);
    expect(find.text(_en.documentsPassportHint), findsOneWidget);
    // Tapping the disabled row opens nothing.
    await tester.tap(find.byIcon(AppIcons.paperclip));
    await tester.pumpAndSettle();
    expect(find.text(_en.documentsAddAttachmentTitle), findsNothing);
    expect(find.text(_en.documentsPickTypeTitle), findsOneWidget);
  });

  testWidgets('nine attachments and one upload running reach the limit '
      'too', (tester) async {
    final nine = DocumentsStatus(
      complete: true,
      passport: _both.passport,
      attachments: _ten.attachments.take(9).toList(),
    );
    when(() => getStatus(any())).thenAnswer((_) async => Right(nine));
    await pumpRouter(tester);
    await go(tester, '/documents');
    uploadChanges.add([
      const UploadJob(
        id: 5,
        type: DocumentType.attachment,
        fileName: 'new.pdf',
        state: UploadJobUploading(),
        progress: 0.5,
      ),
    ]);
    await tester.pump();

    await tester.tap(find.text(_en.documentsUpload));
    await tester.pumpAndSettle();

    expect(find.text(_en.documentsAttachmentLimitNote(10)), findsOneWidget);
  });

  group('the preview (D.15 – D.19)', () {
    Finder openRow(String name) => find.bySemanticsLabel(
      RegExp(RegExp.escape(_en.documentsOpenLabel(name))),
    );

    testWidgets('a stored row opens the preview over D.1; close returns to '
        'D.1, and screen privacy goes on and off', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents');

      await tester.tap(openRow('passport.jpg'));
      await tester.pumpAndSettle();

      expect(top(), '/documents/1');
      expect(find.byType(DocumentPreviewPage), findsOneWidget);
      expect(find.byType(AppTabBar), findsNothing);
      verify(() => getContent(1)).called(1);
      verify(() => privacy.enable()).called(1);
      verifyNever(() => privacy.disable());
      // The file D.1 passed gives the bar its name.
      expect(find.text(ltr('passport.jpg')), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(_en.documentsClosePreview));
      await tester.pumpAndSettle();

      expect(top(), '/documents');
      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(find.byType(DocumentsPage), findsOneWidget);
      // The cubit turns it off as it closes, after the page goes.
      await tester.runAsync(pumpEventQueue);
      verify(() => privacy.disable()).called(1);
    });

    testWidgets('the attachment row opens the attachment', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents');

      await tester.tap(openRow('transcript.pdf'));
      await tester.pumpAndSettle();

      expect(top(), '/documents/2');
      verify(() => getContent(2)).called(1);
      expect(find.text(ltr('transcript.pdf')), findsOneWidget);
    });

    testWidgets('three attachments: the middle row opens that file, and '
        'only it', (tester) async {
      when(() => getStatus(any())).thenAnswer((_) async => const Right(_three));
      await pumpRouter(tester);
      await go(tester, '/documents');

      await tester.tap(openRow('second.pdf'));
      await tester.pumpAndSettle();

      expect(top(), '/documents/12');
      verify(() => getContent(12)).called(1);
      verifyNever(() => getContent(11));
      verifyNever(() => getContent(13));
      expect(find.text(ltr('second.pdf')), findsOneWidget);
      expect(find.text(ltr('first.pdf')), findsNothing);
      // The attachment's preview: its type, the trash, and no Replace.
      expect(find.text(_en.documentsAttachment), findsWidgets);
      expect(find.text(_en.documentsReplace), findsNothing);
      expect(find.byIcon(AppIcons.trash2), findsOneWidget);
    });

    testWidgets('D.1 passes the file: the preview reads no status of its '
        'own', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents');
      verify(() => getStatus(any())).called(1);

      await tester.tap(openRow('transcript.pdf'));
      await tester.pumpAndSettle();

      verifyNever(() => getStatus(any()));
    });

    testWidgets('two taps in one frame open one preview', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents');

      await tester.tap(openRow('passport.jpg'));
      await tester.tap(openRow('passport.jpg'), warnIfMissed: false);
      await tester.pumpAndSettle();
      verify(() => getContent(1)).called(1);

      await tester.tap(find.bySemanticsLabel(_en.documentsClosePreview));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(find.byType(DocumentsPage), findsOneWidget);
    });

    testWidgets('two close taps in one frame close only the preview', (
      tester,
    ) async {
      await pumpRouter(tester);
      await go(tester, '/documents');
      await tester.tap(openRow('passport.jpg'));
      await tester.pumpAndSettle();

      final close = find.bySemanticsLabel(_en.documentsClosePreview);
      await tester.tap(close);
      await tester.tap(close, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(DocumentsPage), findsOneWidget);
    });

    testWidgets('/documents/passport goes back to /documents', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents/passport');

      expect(uri(), '/documents');
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(find.byType(DocumentPreviewPage), findsNothing);
      verifyNever(() => getContent(any()));
    });

    testWidgets('a nine-digit id is a preview; ten digits is not', (
      tester,
    ) async {
      when(() => getStatus(any())).thenAnswer(
        (_) async => const Right(
          DocumentsStatus(
            complete: false,
            attachments: [
              StoredDocument(
                id: 999999999,
                type: DocumentType.attachment,
                fileName: 'big-id.pdf',
                kind: FileKind.pdf,
              ),
            ],
          ),
        ),
      );
      await pumpRouter(tester);
      await go(tester, '/documents/999999999');
      expect(find.byType(DocumentPreviewPage), findsOneWidget);
      verify(() => getContent(999999999)).called(1);

      await go(tester, '/documents/1234567890');
      expect(uri(), '/documents');
      expect(find.byType(DocumentPreviewPage), findsNothing);
    });

    testWidgets('an id the list does not hold goes back to /documents, '
        'after one refresh', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents/999');

      expect(uri(), '/documents');
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(find.byType(DocumentPreviewPage), findsNothing);
      // The cached status, then one fresh read; the file is never fetched.
      verify(() => getStatus(any())).called(greaterThanOrEqualTo(2));
      verifyNever(() => getContent(any()));
    });

    testWidgets('Replace closes the preview and opens D.3 for the type, '
        'with no D.9', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents');
      await tester.tap(openRow('passport.jpg'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_en.documentsReplace));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(find.text(_en.documentsAddPassportTitle), findsOneWidget);
      expect(find.text(_en.documentsReplacePassportTitle), findsNothing);
      expect(find.text(_en.documentsPickTypeTitle), findsNothing);
    });

    testWidgets('an attachment has no Replace at all', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents');
      await tester.tap(openRow('transcript.pdf'));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentPreviewPage), findsOneWidget);
      expect(find.text(_en.documentsReplace), findsNothing);
    });

    testWidgets("a passport replacement still uploading takes the passport's "
        'Replace away; a failed attachment upload takes nothing', (
      tester,
    ) async {
      await pumpRouter(tester);
      await go(tester, '/documents');
      uploadChanges.add([
        const UploadJob(
          id: 1,
          type: DocumentType.passport,
          fileName: 'new-passport.jpg',
          state: UploadJobUploading(),
          progress: 0.5,
        ),
        const UploadJob(
          id: 2,
          type: DocumentType.attachment,
          fileName: 'new.pdf',
          state: UploadJobFailed(UploadFailure.network),
        ),
      ]);
      await tester.pumpAndSettle();

      await tester.tap(openRow('passport.jpg'));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentPreviewPage), findsOneWidget);
      expect(find.text(_en.documentsReplace), findsNothing);
      await tester.tap(find.bySemanticsLabel(_en.documentsClosePreview));
      await tester.pumpAndSettle();

      // An attachment never has Replace, and the upload doesn't touch its
      // trash.
      await tester.tap(openRow('transcript.pdf'));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsReplace), findsNothing);
      expect(
        tester
            .widget<AppBareIconButton>(
              find.ancestor(
                of: find.byIcon(AppIcons.trash2),
                matching: find.byType(AppBareIconButton),
              ),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('a guest opening a preview lands on Sign in, with where '
        'from', (tester) async {
      await pumpRouter(tester, initial: const AuthState.guest());
      await go(tester, '/documents/18');

      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(uri(), '/sign-in?from=%2Fdocuments%2F18');
      verifyNever(() => getContent(any()));
    });

    testWidgets('a link needs no special case: it has the type, the name, '
        'the trash and, for the passport, Replace; close goes to My '
        'documents', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents/1');

      expect(find.byType(DocumentPreviewPage), findsOneWidget);
      // The preview finds the file by its id in the status.
      expect(find.text(ltr('passport.jpg')), findsOneWidget);
      expect(find.text(_en.documentsPassport), findsWidgets);
      expect(find.text(_en.documentsReplace), findsOneWidget);
      expect(find.byIcon(AppIcons.trash2), findsOneWidget);
      verify(() => getContent(1)).called(1);

      await tester.tap(find.bySemanticsLabel(_en.documentsClosePreview));
      await tester.pumpAndSettle();

      expect(uri(), '/documents');
      expect(find.byType(DocumentsPage), findsOneWidget);
    });

    testWidgets('a link to an attachment shows its name and type, with no '
        'Replace', (tester) async {
      when(() => getStatus(any())).thenAnswer((_) async => const Right(_three));
      await pumpRouter(tester);
      await go(tester, '/documents/13');

      expect(find.text(ltr('third.pdf')), findsOneWidget);
      expect(find.text(_en.documentsAttachment), findsWidgets);
      expect(find.text(_en.documentsReplace), findsNothing);
      expect(find.byIcon(AppIcons.trash2), findsOneWidget);
      verify(() => getContent(13)).called(1);
    });

    testWidgets("Replace on a link's passport lands on My documents, where "
        'Upload goes on', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents/1');

      await tester.tap(find.text(_en.documentsReplace));
      await tester.pumpAndSettle();

      expect(uri(), '/documents');
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(find.byType(DocumentPreviewPage), findsNothing);
    });

    testWidgets('a link to an id the list does not hold, pushed over D.1, '
        'pops back to D.1', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents');

      unawaited(router.push<Object?>('/documents/999'));
      await tester.pumpAndSettle();

      expect(top(), '/documents');
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(find.byType(DocumentPreviewPage), findsNothing);
      verifyNever(() => getContent(any()));
    });

    testWidgets('a file gone from the server while D.1 still shows it: the '
        'download answers 404, the preview closes to D.1 and the file is '
        'gone from the list', (tester) async {
      await pumpRouter(tester);
      await go(tester, '/documents');
      expect(find.text(ltr('passport.jpg')), findsOneWidget);
      // The repository refreshes its copy on a download 404, so the list's
      // stream carries the status without the file.
      when(() => getContent(1)).thenAnswer((_) async {
        statusChanges.add(_onlyAttachment);
        return const Left(Failure.server(statusCode: 404));
      });

      await tester.tap(openRow('passport.jpg'));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(top(), '/documents');
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(find.text(ltr('passport.jpg')), findsNothing);
      expect(find.text(ltr('transcript.pdf')), findsOneWidget);
      // D.18 ("still saved in your documents") is never shown for it.
      expect(find.text(_en.documentsPreviewCannotShowTitle), findsNothing);
    });

    group('delete (D.8)', () {
      Finder trash() => find.bySemanticsLabel(_en.documentsPreviewDeleteLabel);

      Finder sheetButton(String label) => find.descendant(
        of: find.byType(AppConfirmSheet),
        matching: find.widgetWithText(AppButton, label),
      );

      Future<void> openPassport(WidgetTester tester) async {
        await pumpRouter(tester);
        await go(tester, '/documents');
        await tester.tap(openRow('passport.jpg'));
        await tester.pumpAndSettle();
      }

      testWidgets('trash → Delete closes the preview, and D.1 no longer '
          'lists the file, with no second read', (tester) async {
        await openPassport(tester);
        // D.1's load is the only read: D.1 passes the file to the preview.
        verify(() => getStatus(any())).called(1);

        await tester.tap(trash());
        await tester.pumpAndSettle();
        expect(find.byType(AppConfirmSheet), findsOneWidget);
        expect(find.text(_en.documentsDeleteTitle), findsOneWidget);
        await tester.tap(sheetButton(_en.documentsDelete));
        await tester.pumpAndSettle();

        verify(() => deleteDocument(1)).called(1);
        expect(find.byType(DocumentPreviewPage), findsNothing);
        expect(top(), '/documents');
        expect(find.byType(DocumentsPage), findsOneWidget);
        expect(find.text(ltr('passport.jpg')), findsNothing);
        expect(find.text(ltr('transcript.pdf')), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
        verifyNever(() => getStatus(any()));
      });

      testWidgets('Cancel makes no call and the preview stays', (
        tester,
      ) async {
        await openPassport(tester);

        await tester.tap(trash());
        await tester.pumpAndSettle();
        await tester.tap(sheetButton(_en.documentsDeleteCancel));
        await tester.pumpAndSettle();

        verifyNever(() => deleteDocument(any()));
        expect(find.byType(DocumentPreviewPage), findsOneWidget);
        expect(find.byType(AppConfirmSheet), findsNothing);
      });

      testWidgets('a failure keeps the preview and the file, with the error '
          'note', (tester) async {
        when(() => deleteDocument(any())).thenAnswer(
          (_) async => const Left(Failure.server(statusCode: 500)),
        );
        await openPassport(tester);

        await tester.tap(trash());
        await tester.pumpAndSettle();
        await tester.tap(sheetButton(_en.documentsDelete));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.byType(DocumentPreviewPage), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.text(_en.documentsDeleteFailed),
          ),
          findsOneWidget,
        );
        expect(find.text(ltr('passport.jpg')), findsOneWidget);
        // The trash works again.
        expect(
          tester
              .widget<AppBareIconButton>(
                find.ancestor(
                  of: find.byIcon(AppIcons.trash2),
                  matching: find.byType(AppBareIconButton),
                ),
              )
              .onPressed,
          isNotNull,
        );
      });

      testWidgets('offline: the note, no sheet and no call', (tester) async {
        await openPassport(tester);
        when(
          () => getConnectivity(any()),
        ).thenAnswer((_) async => const Right(ConnectivityStatus.offline));

        await tester.tap(trash());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.byType(AppConfirmSheet), findsNothing);
        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.text(_en.offlineBanner),
          ),
          findsOneWidget,
        );
        verifyNever(() => deleteDocument(any()));
        expect(find.byType(DocumentPreviewPage), findsOneWidget);
      });

      testWidgets("an attachment's trash deletes that attachment and "
          'closes the preview', (tester) async {
        when(
          () => getStatus(any()),
        ).thenAnswer((_) async => const Right(_three));
        await pumpRouter(tester);
        await go(tester, '/documents');
        await tester.tap(openRow('second.pdf'));
        await tester.pumpAndSettle();

        await tester.tap(trash());
        await tester.pumpAndSettle();
        expect(
          find.text('${ltr('second.pdf')}\n${_en.documentsDeleteBody}'),
          findsOneWidget,
        );
        await tester.tap(sheetButton(_en.documentsDelete));
        await tester.pumpAndSettle();

        verify(() => deleteDocument(12)).called(1);
        expect(find.byType(DocumentPreviewPage), findsNothing);
        expect(find.byType(DocumentsPage), findsOneWidget);
      });

      testWidgets('a link has the trash, and it works', (tester) async {
        await pumpRouter(tester);
        await go(tester, '/documents/1');

        expect(find.byType(DocumentPreviewPage), findsOneWidget);
        await tester.tap(trash());
        await tester.pumpAndSettle();
        await tester.tap(sheetButton(_en.documentsDelete));
        await tester.pumpAndSettle();

        verify(() => deleteDocument(1)).called(1);
        expect(uri(), '/documents');
        expect(find.byType(DocumentsPage), findsOneWidget);
      });

      testWidgets('a replacement still uploading draws the trash disabled; '
          'a failed upload does not', (tester) async {
        await pumpRouter(tester);
        await go(tester, '/documents');
        uploadChanges.add([
          const UploadJob(
            id: 1,
            type: DocumentType.passport,
            fileName: 'new-passport.jpg',
            state: UploadJobUploading(),
            progress: 0.5,
          ),
          const UploadJob(
            id: 2,
            type: DocumentType.attachment,
            fileName: 'new.pdf',
            state: UploadJobFailed(UploadFailure.network),
          ),
        ]);
        await tester.pumpAndSettle();

        await tester.tap(openRow('passport.jpg'));
        await tester.pumpAndSettle();
        final disabled = tester.widget<AppBareIconButton>(
          find.ancestor(
            of: find.byIcon(AppIcons.trash2),
            matching: find.byType(AppBareIconButton),
          ),
        );
        expect(disabled.onPressed, isNull);
        await tester.tap(find.byIcon(AppIcons.trash2));
        await tester.pumpAndSettle();
        expect(find.byType(AppConfirmSheet), findsNothing);
        await tester.tap(find.bySemanticsLabel(_en.documentsClosePreview));
        await tester.pumpAndSettle();

        await tester.tap(openRow('transcript.pdf'));
        await tester.pumpAndSettle();
        final enabled = tester.widget<AppBareIconButton>(
          find.ancestor(
            of: find.byIcon(AppIcons.trash2),
            matching: find.byType(AppBareIconButton),
          ),
        );
        expect(enabled.onPressed, isNotNull);
      });

      testWidgets('two confirm taps in one frame send one request', (
        tester,
      ) async {
        await openPassport(tester);

        await tester.tap(trash());
        await tester.pumpAndSettle();
        final button = sheetButton(_en.documentsDelete);
        await tester.tap(button);
        await tester.tap(button, warnIfMissed: false);
        await tester.pumpAndSettle();

        verify(() => deleteDocument(1)).called(1);
      });
    });

    group('delete from D.1', () {
      testWidgets('the trash → Delete takes the row out of the list', (
        tester,
      ) async {
        await pumpRouter(tester);
        await go(tester, '/documents');

        await tester.tap(
          find.bySemanticsLabel(_en.documentsDeleteLabel('transcript.pdf')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AppConfirmSheet),
            matching: find.widgetWithText(AppButton, _en.documentsDelete),
          ),
        );
        await tester.pumpAndSettle();

        verify(() => deleteDocument(2)).called(1);
        expect(find.text(ltr('transcript.pdf')), findsNothing);
        expect(find.text(ltr('passport.jpg')), findsOneWidget);
      });
    });

    testWidgets('a failed fetch shows D.18 and Try again fetches again', (
      tester,
    ) async {
      when(
        () => getContent(any()),
      ).thenAnswer((_) async => const Left(Failure.server(statusCode: 500)));
      await pumpRouter(tester);
      await go(tester, '/documents');
      await tester.tap(openRow('passport.jpg'));
      await tester.pumpAndSettle();

      expect(find.text(_en.documentsPreviewErrorTitle), findsOneWidget);
      await tester.tap(find.text(_en.documentsTryAgain));
      await tester.pumpAndSettle();
      verify(() => getContent(1)).called(2);
    });
  });
}
