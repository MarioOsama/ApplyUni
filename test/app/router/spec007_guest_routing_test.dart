// Spec 007's guest and deep-link flows (US9, T063; contracts/routing-and-slots
// .md §1 and §2) in one suite, on the app's real router with the real auth
// pages over stub use cases: a guest's Applications and Profile tabs, and a
// guest who opens an application, My documents or a preview, signs in, and
// lands there for the new account. Use cases are mocked: no real network.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/guest_tab_prompt.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/application_details_page.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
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
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/applications/applications_mocks.dart';
import '../../features/applications/applications_samples.dart';
import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/auth/sign_in_test_setup.dart';
import '../../helpers/fake_explore.dart';
import '../../helpers/fake_settings.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_applications.dart';
import '../../helpers/pump_app.dart';

class _MockGetStatus extends Mock implements GetDocumentsStatusUseCase {}

class _MockWatchStatus extends Mock implements WatchDocumentsStatusUseCase {}

class _MockWatchUploads extends Mock implements WatchUploadsUseCase {}

class _MockPick extends Mock implements PickDocumentUseCase {}

class _MockDiscard extends Mock implements DiscardPickedFileUseCase {}

class _MockStart extends Mock implements StartUploadUseCase {}

class _MockRetry extends Mock implements RetryUploadUseCase {}

class _MockCancel extends Mock implements CancelUploadUseCase {}

class _MockDismiss extends Mock implements DismissUploadUseCase {}

class _MockDelete extends Mock implements DeleteDocumentUseCase {}

class _MockSettings extends Mock implements AppSettingsOpener {}

class _MockGetContent extends Mock implements GetDocumentContentUseCase {}

class _MockPrivacy extends Mock implements ScreenPrivacy {}

// A 1 x 1 PNG, so the preview's image decodes.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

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

void main() {
  late AuthBloc authBloc;
  late GoRouter router;
  late MockGetApplicationUseCase getApplication;
  late _MockGetStatus getStatus;
  late _MockGetContent getContent;
  late int summaryCubitsMade;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetApplicationParams(1));
    registerFallbackValue(const GetApplicationLabelsParams(departmentId: 1));
    registerFallbackValue(const GetUniversityRowsParams([]));
    registerFallbackValue(const GetDocumentsStatusParams());
    registerFallbackValue(DocumentType.passport);
  });

  setUp(() {
    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    registerFakeSettings(sl);
    registerFakeSignIn(sl);
    // MA.1, over an empty list that never asks the server.
    registerNoApplications();

    final getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));

    // MA.2: an application with two universities, until a test says not
    // found.
    getApplication = MockGetApplicationUseCase();
    when(() => getApplication(any())).thenAnswer(
      (_) async => Right(
        ApplicationFound(
          ApplicationDetails(
            summary: ApplicationsSamples.application(
              id: 25,
              universityCount: 2,
            ),
          ),
        ),
      ),
    );
    final getLabels = MockGetApplicationLabelsUseCase();
    when(
      () => getLabels(any()),
    ).thenAnswer((_) async => const Right(ApplicationLabels.none));
    final getRows = MockGetUniversityRowsUseCase();
    when(() => getRows(any())).thenAnswer(
      (_) async => const Right([
        UniversityRowInfo(name: 'APU', fee: r'5800$', opensDetails: true),
        UniversityRowInfo(name: 'Gone', opensDetails: false),
      ]),
    );
    sl.registerFactory<ApplicationDetailsCubit>(
      () => ApplicationDetailsCubit(
        getApplication: getApplication,
        getLabels: getLabels,
        getRows: getRows,
        getConnectivity: getConnectivity,
      ),
    );

    // D.1 and the preview: both slots filled, nothing uploading.
    getStatus = _MockGetStatus();
    when(() => getStatus(any())).thenAnswer((_) async => const Right(_both));
    final watchStatus = _MockWatchStatus();
    when(
      () => watchStatus(any()),
    ).thenAnswer((_) => const Stream<DocumentsStatus>.empty());
    final watchUploads = _MockWatchUploads();
    when(() => watchUploads(any())).thenAnswer(
      (_) => Stream<List<UploadJob>>.value(const []),
    );
    final watchConnectivity = MockWatchConnectivityUseCase();
    when(
      () => watchConnectivity(any()),
    ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
    final deleteDocument = _MockDelete();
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
    getContent = _MockGetContent();
    when(() => getContent(any())).thenAnswer(
      (_) async => Right(DocumentContent(kind: FileKind.png, bytes: _png)),
    );
    final privacy = _MockPrivacy();
    when(privacy.enable).thenAnswer((_) async {});
    when(privacy.disable).thenAnswer((_) async {});
    when(() => privacy.captured).thenAnswer((_) => const Stream<bool>.empty());
    // The route's temporary type-to-id bridge (T091) reads the status itself.
    sl
      ..registerLazySingleton<GetDocumentsStatusUseCase>(() => getStatus)
      ..registerFactory<DocumentPreviewCubit>(
        () => DocumentPreviewCubit(
          getStatus: getStatus,
          getContent: getContent,
          deleteDocument: deleteDocument,
          getConnectivity: getConnectivity,
          screenPrivacy: privacy,
        ),
      );
  });

  tearDown(sl.reset);

  GoRouter createRouter([Listenable? refresh]) => AppRouter.create(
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

  /// The app's router, as a guest after a cold start.
  Future<void> pumpAsGuest(WidgetTester tester) async {
    authBloc = testAuthBloc(const AuthState.guest());
    addTearDown(authBloc.close);
    final refresh = AuthRefresh(authBloc);
    addTearDown(refresh.dispose);
    router = createRouter(refresh);
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      wrap: (app) => BlocProvider<AuthBloc>.value(value: authBloc, child: app),
    );
  }

  // The router's location. A screen pushed over a tab (Sign in from G.5)
  // doesn't change it; `shown` is the screen on top.
  String uri() => router.routerDelegate.currentConfiguration.uri.toString();

  String shown() => router.routerDelegate.state.uri.toString();

  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester) async {
    authBloc.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();
  }

  Future<void> tapTab(WidgetTester tester, AppTab tab) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(tab.label(_en)),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('the tabs', () {
    testWidgets('a guest on Applications sees G.5, and signing in from it '
        'opens MA.1', (tester) async {
      await pumpAsGuest(tester);
      await tapTab(tester, AppTab.applications);

      expect(uri(), AppRoutes.applicationsPath);
      expect(
        tester.widget<GuestTabPrompt>(find.byType(GuestTabPrompt)).tab,
        AppTab.applications,
      );
      expect(find.byType(ApplicationsPage), findsNothing);
      verifyNever(() => getApplication(any()));

      await tester.tap(find.widgetWithText(AppButton, _en.guestPromptSignIn));
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        shown(),
        AppRoutes.withFrom(AppRoutes.signInPath, AppRoutes.applicationsPath),
      );

      await signIn(tester);

      expect(find.byType(SignInPage), findsNothing);
      expect(uri(), AppRoutes.applicationsPath);
      expect(find.byType(GuestTabPrompt), findsNothing);
      expect(find.byType(ApplicationsPage), findsOneWidget);
    });

    testWidgets('a guest on Profile sees G.7, with no documents row and no '
        'summary read', (tester) async {
      await pumpAsGuest(tester);
      await tapTab(tester, AppTab.profile);

      expect(find.byType(GuestSettingsPage), findsOneWidget);
      expect(find.byType(DocumentsEntryRow), findsNothing);
      expect(find.text(_en.documentsTitle), findsNothing);
      expect(summaryCubitsMade, 0);
      verifyNever(() => getStatus(any()));
    });
  });

  group('deep links', () {
    testWidgets('/applications/25 → Sign in → MA.2 for the new account', (
      tester,
    ) async {
      await pumpAsGuest(tester);
      await go(tester, '/applications/25');

      expect(find.byType(ApplicationDetailsPage), findsNothing);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(uri(), '/sign-in?from=%2Fapplications%2F25');
      // Nothing is asked for a guest.
      verifyNever(() => getApplication(any()));

      await signIn(tester);

      expect(find.byType(SignInPage), findsNothing);
      expect(uri(), '/applications/25');
      expect(find.byType(ApplicationDetailsPage), findsOneWidget);
      expect(find.text(_en.applicationsDetailTitle), findsOneWidget);
      verify(() => getApplication(const GetApplicationParams(25))).called(1);
    });

    testWidgets('/applications/25 → Sign in → MA.7 when the new account has '
        'no such application', (tester) async {
      when(
        () => getApplication(any()),
      ).thenAnswer((_) async => const Right(ApplicationNotFound()));
      await pumpAsGuest(tester);
      await go(tester, '/applications/25');
      expect(find.byType(SignInPage), findsOneWidget);

      await signIn(tester);

      expect(uri(), '/applications/25');
      expect(find.byType(ApplicationDetailsPage), findsOneWidget);
      expect(find.text(_en.applicationsNotFoundTitle), findsOneWidget);
      verify(() => getApplication(const GetApplicationParams(25))).called(1);
    });

    testWidgets('/documents → Sign in → D.1', (tester) async {
      await pumpAsGuest(tester);
      await go(tester, '/documents');

      expect(find.byType(DocumentsPage), findsNothing);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(uri(), '/sign-in?from=%2Fdocuments');
      verifyNever(() => getStatus(any()));

      await signIn(tester);

      expect(find.byType(SignInPage), findsNothing);
      expect(uri(), '/documents');
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(find.text(_en.documentsPassport), findsOneWidget);
      verify(() => getStatus(any())).called(1);
    });

    testWidgets('/documents/1 → Sign in → the preview of file 1, opened '
        'from a link: type, name, Replace and trash like any preview, and '
        'close goes to My documents', (tester) async {
      await pumpAsGuest(tester);
      await go(tester, '/documents/1');

      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(find.byType(SignInPage), findsOneWidget);
      expect(uri(), '/sign-in?from=%2Fdocuments%2F1');
      verifyNever(() => getContent(any()));

      await signIn(tester);

      expect(find.byType(SignInPage), findsNothing);
      expect(uri(), '/documents/1');
      expect(find.byType(DocumentPreviewPage), findsOneWidget);
      verify(() => getContent(1)).called(1);
      // The preview finds the file by its id in the status.
      expect(find.text(ltr('passport.jpg')), findsOneWidget);
      // No cold-link variant: the passport has Replace and every file has
      // the trash.
      expect(find.text(_en.documentsReplace), findsOneWidget);
      expect(
        find.bySemanticsLabel(_en.documentsPreviewDeleteLabel),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel(_en.documentsClosePreview));
      await tester.pumpAndSettle();

      expect(uri(), '/documents');
      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(find.byType(DocumentsPage), findsOneWidget);
    });

    testWidgets('a guest opening the old /documents/passport lands on Sign '
        'in with no `from` (it is not a return path), and signing in does '
        'not open a preview', (tester) async {
      await pumpAsGuest(tester);
      await go(tester, '/documents/passport');
      expect(find.byType(SignInPage), findsOneWidget);
      expect(uri(), isNot(contains('from=')));

      await signIn(tester);

      expect(find.byType(SignInPage), findsNothing);
      expect(find.byType(DocumentPreviewPage), findsNothing);
      verifyNever(() => getContent(any()));
    });

    testWidgets('a guest opening a link to a file that is gone signs in and '
        'is sent on to /documents', (tester) async {
      await pumpAsGuest(tester);
      await go(tester, '/documents/999');
      expect(uri(), '/sign-in?from=%2Fdocuments%2F999');

      await signIn(tester);

      expect(uri(), '/documents');
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(find.byType(DocumentPreviewPage), findsNothing);
      verifyNever(() => getContent(any()));
    });
  });

  group('isValidReturnPath', () {
    // The real route table, not a fake one.
    late RouteMatcher matches;

    setUp(() async {
      authBloc = testAuthBloc(const AuthState.guest());
      addTearDown(authBloc.close);
      router = createRouter();
      addTearDown(router.dispose);
      matches = AuthGuard.matcherOf(router);
    });

    test('accepts an application, My documents and a file preview', () {
      for (final path in [
        '/applications/25',
        '/documents',
        '/documents/18',
        '/documents/999999999',
        '/documents/18?x=1',
      ]) {
        expect(isValidReturnPath(path, matches), isTrue, reason: path);
      }
    });

    test('the paths are account-only', () {
      for (final path in [
        '/applications/25',
        '/documents',
        '/documents/18',
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
    });

    test('a preview path that is not a file id is dropped, though the '
        "route's pattern matches it: its redirect would only go to "
        '/documents', () {
      for (final path in [
        '/documents/passport',
        '/documents/attachment',
        '/documents/foo',
        '/documents/1234567890',
        '/documents/-5',
        '/documents/1.5',
        '/documents/',
      ]) {
        expect(isValidReturnPath(path, matches), isFalse, reason: path);
      }
    });

    test('a path with no route, a scheme or a host is dropped', () {
      for (final path in [
        '/documents/18/extra',
        '/documents/passport/extra',
        '/document',
        'documents',
        'https://evil.example/documents',
        '//evil.example/documents',
        null,
      ]) {
        expect(isValidReturnPath(path, matches), isFalse, reason: '$path');
      }
    });
  });
}
