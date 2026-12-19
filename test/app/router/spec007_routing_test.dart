// Spec 007's router flows (contracts/routing-and-slots.md §1, T067) in one
// suite, on the app's real router: the access of the four new paths, a
// non-digit application id, an unknown preview type, and the two longer
// round trips (Profile → My documents → preview and back out; Review → My
// documents and back, with Review's documents check run again). The longer
// variants of each piece live in the files named beside them, which this
// suite does not repeat:
//
// - `spec007_guest_routing_test.dart`: guests, the sign-in return and the
//   tabs;
// - `applications_routes_test.dart`: MA.2 and MA.7 in full;
// - `documents_routes_test.dart`: D.1, the preview, Replace and delete;
// - `spec006_routing_test.dart` and `apply_routes_test.dart`: the apply flow.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/application_details_page.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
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
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/applications/applications_mocks.dart';
import '../../features/apply/apply_mocks.dart';
import '../../features/apply/apply_samples.dart';
import '../../features/auth/auth_samples.dart';
import '../../helpers/apply_flow_harness.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_applications.dart';

class _MockGetStatus extends Mock implements GetDocumentsStatusUseCase {}

class _MockWatchStatus extends Mock implements WatchDocumentsStatusUseCase {}

class _MockWatchUploads extends Mock implements WatchUploadsUseCase {}

class _MockGetContent extends Mock implements GetDocumentContentUseCase {}

class _MockPrivacy extends Mock implements ScreenPrivacy {}

class _MockSettings extends Mock implements AppSettingsOpener {}

class _MockPick extends Mock implements PickDocumentUseCase {}

class _MockDiscard extends Mock implements DiscardPickedFileUseCase {}

class _MockStart extends Mock implements StartUploadUseCase {}

class _MockRetry extends Mock implements RetryUploadUseCase {}

class _MockCancel extends Mock implements CancelUploadUseCase {}

class _MockDismiss extends Mock implements DismissUploadUseCase {}

class _MockDelete extends Mock implements DeleteDocumentUseCase {}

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
  late ApplyFlowHarness app;
  late _MockGetStatus documentsStatus;
  late MockGetApplicationUseCase getApplication;
  late _MockGetContent getContent;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetDocumentsStatusParams());
    registerFallbackValue(DocumentType.passport);
    registerFallbackValue(const GetApplicationParams(1));
    registerFallbackValue(const GetApplicationLabelsParams(departmentId: 1));
    registerFallbackValue(const GetUniversityRowsParams([]));
  });

  setUp(() {
    registerFakeProfile();
    // The apply flow's cubits, the router's real stack and the fake Explore.
    app = ApplyFlowHarness()..setUp();
    // The Applications tab, which the tab shell builds.
    registerNoApplications();

    // MA.2 / MA.7: a lookup nothing in this suite is expected to make.
    getApplication = MockGetApplicationUseCase();
    final getLabels = MockGetApplicationLabelsUseCase();
    when(
      () => getLabels(any()),
    ).thenAnswer((_) async => const Right(ApplicationLabels.none));
    final getRows = MockGetUniversityRowsUseCase();
    final getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    sl.registerFactory<ApplicationDetailsCubit>(
      () => ApplicationDetailsCubit(
        getApplication: getApplication,
        getLabels: getLabels,
        getRows: getRows,
        getConnectivity: getConnectivity,
      ),
    );

    // My documents (D.1), its summary row on Profile and the preview: the
    // use cases are mocks, with both documents uploaded.
    documentsStatus = _MockGetStatus();
    when(
      () => documentsStatus(any()),
    ).thenAnswer((_) async => const Right(_both));
    final watchStatus = _MockWatchStatus();
    when(() => watchStatus(any())).thenAnswer((_) => const Stream.empty());
    final watchUploads = _MockWatchUploads();
    when(() => watchUploads(any())).thenAnswer(
      (_) => Stream.value(const <UploadJob>[]),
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
          getStatus: documentsStatus,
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
      )
      ..registerFactory<DocumentsSummaryCubit>(
        () => DocumentsSummaryCubit(
          getStatus: documentsStatus,
          watchStatus: watchStatus,
        ),
      );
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
      ..registerLazySingleton<GetDocumentsStatusUseCase>(() => documentsStatus)
      ..registerFactory<DocumentPreviewCubit>(
        () => DocumentPreviewCubit(
          getStatus: documentsStatus,
          getContent: getContent,
          deleteDocument: deleteDocument,
          getConnectivity: getConnectivity,
          screenPrivacy: privacy,
        ),
      );
  });

  tearDown(sl.reset);

  // A pushed page doesn't change the router's `uri`, only the last matched
  // route.
  String top() =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  Future<void> go(WidgetTester tester, String location) async {
    app.router.go(location);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(_en.actionBack));
    await tester.pumpAndSettle();
  }

  Future<void> pumpSignedIn(WidgetTester tester) => app.pump(
    tester,
    initial: const AuthState.authenticated(student: sampleStudent),
  );

  group('access of the four paths (accessOf, RT §1)', () {
    test('Applications is open to guests, which see G.5 on it', () {
      expect(accessOf(AppRoutes.applicationsPath), RouteAccess.guestAllowed);
    });

    test('one application, My documents and a preview are account-only', () {
      expect(
        accessOf(AppRoutes.applicationDetailsPath(25)),
        RouteAccess.accountOnly,
      );
      expect(accessOf(AppRoutes.documentsPath), RouteAccess.accountOnly);
      for (final id in [1, 18, 999999999]) {
        expect(
          accessOf(AppRoutes.documentPreviewPath(id)),
          RouteAccess.accountOnly,
          reason: '$id',
        );
      }
    });

    test('the locations build from their patterns', () {
      expect(AppRoutes.applicationsPath, '/applications');
      expect(AppRoutes.applicationDetailsPath(25), '/applications/25');
      expect(AppRoutes.documentsPath, '/documents');
      expect(AppRoutes.documentPreviewPath(18), '/documents/18');
    });
  });

  group('a path the app does not know the value of', () {
    testWidgets('/applications/12abc (not digits only) is MA.7, with no '
        'request', (tester) async {
      await pumpSignedIn(tester);
      await go(tester, '/applications/12abc');

      expect(find.byType(ApplicationDetailsPage), findsOneWidget);
      expect(find.text(_en.applicationsNotFoundTitle), findsOneWidget);
      verifyNever(() => getApplication(any()));
    });

    testWidgets('an id of ten digits is MA.7 too: the pattern allows nine', (
      tester,
    ) async {
      await pumpSignedIn(tester);
      await go(tester, '/applications/1234567890');

      expect(find.text(_en.applicationsNotFoundTitle), findsOneWidget);
      verifyNever(() => getApplication(any()));
    });

    testWidgets('/documents/foo goes back to /documents, with no content '
        'asked for', (tester) async {
      await pumpSignedIn(tester);
      await go(tester, '/documents/foo');

      expect(top(), AppRoutes.documentsPath);
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(find.byType(DocumentPreviewPage), findsNothing);
      verifyNever(() => getContent(any()));
    });
  });

  group('Profile → My documents → a preview, and back out', () {
    testWidgets('Profile → D.1 → preview → close → D.1 → back → Profile, '
        'with the tab bar back', (tester) async {
      await pumpSignedIn(tester);
      await go(tester, AppRoutes.profilePath);
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.byType(AppTabBar), findsOneWidget);

      // Profile's row (D.14) opens D.1 over the tabs.
      await tester.tap(
        find.ancestor(
          of: find.text(isolate(_en.documentsTitle)),
          matching: find.byType(AppListRow),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DocumentsEntryRow), findsNothing);
      expect(top(), AppRoutes.documentsPath);
      expect(find.byType(DocumentsPage), findsOneWidget);
      expect(find.byType(AppTabBar), findsNothing);

      // A stored file's row opens its preview (D.15) over D.1.
      await tester.tap(
        find.bySemanticsLabel(
          RegExp(RegExp.escape(_en.documentsOpenLabel('passport.jpg'))),
        ),
      );
      await tester.pumpAndSettle();
      expect(top(), AppRoutes.documentPreviewPath(1));
      expect(find.byType(DocumentPreviewPage), findsOneWidget);
      verify(() => getContent(1)).called(1);

      // Close goes back to D.1, which was kept under it.
      await tester.tap(find.bySemanticsLabel(_en.documentsClosePreview));
      await tester.pumpAndSettle();
      expect(top(), AppRoutes.documentsPath);
      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(find.byType(DocumentsPage), findsOneWidget);

      // Back goes to Profile, not to the preview or out of the app.
      await back(tester);
      expect(top(), AppRoutes.profilePath);
      expect(find.byType(DocumentsPage), findsNothing);
      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.byType(AppTabBar), findsOneWidget);
    });
  });

  group('Review → My documents → back → Review checks again (FR-023c)', () {
    late MockGetDocumentsStatusUseCase reviewStatus;

    // Review's check: the attachment is missing when Review opens, and the
    // student has uploaded it by the time My documents closes.
    const missingAttachment = DocumentsStatus(
      complete: false,
      passport: StoredDocument(
        id: 1,
        type: DocumentType.passport,
        fileName: 'passport.jpg',
        kind: FileKind.jpg,
      ),
    );

    setUp(() async {
      reviewStatus = MockGetDocumentsStatusUseCase();
      when(
        () => reviewStatus(const GetDocumentsStatusParams()),
      ).thenAnswer((_) async => const Right(missingAttachment));
      when(
        () => reviewStatus(const GetDocumentsStatusParams(refresh: true)),
      ).thenAnswer((_) async => const Right(_both));

      // The harness's Review cubit asks a check that finds both documents;
      // this one is scripted above, the rest as the harness builds it.
      final watch = sl<WatchSelectionUseCase>();
      final labels = MockGetProgrammeLabelsUseCase();
      when(labels.call).thenAnswer((_) async => ProgrammeLabels.none);
      final findOfferings = MockFindOfferingsUseCase();
      when(() => findOfferings.cached(any())).thenReturn(const []);
      final checkDuplicates = MockCheckDuplicatesUseCase();
      when(
        () => checkDuplicates(any()),
      ).thenAnswer((_) async => DuplicateCheck.unchecked);
      await sl.unregister<ReviewCubit>();
      sl.registerFactoryParam<ReviewCubit, String, void>(
        (owner, _) => ReviewCubit(
          ownerUserId: owner,
          watchSelection: watch,
          getDraft: GetApplicationDraftUseCase(app.repository),
          submitApplication: MockSubmitApplicationUseCase(),
          clearSelection: ClearSelectionUseCase(app.repository),
          removeUniversity: RemoveUniversityUseCase(app.repository),
          findMissing: MockFindMissingUniversitiesUseCase(),
          getLabels: labels,
          findOfferings: findOfferings,
          refreshSelection: RefreshSelectionUseCase(app.repository),
          checkDuplicates: checkDuplicates,
          findArrived: MockFindArrivedApplicationUseCase(),
          getProgramme: programmeStillListed(),
          loadCountries: ApplySamples.loadCountries(),
          getDocumentsStatus: reviewStatus,
        ),
      );
    });

    Finder button(String label) => find.widgetWithText(AppButton, label);

    testWidgets('the notice goes, Send comes back, and the selection is '
        'untouched', (tester) async {
      app.startSelection([1, 2, 3]);
      await pumpSignedIn(tester);
      app.router.go(AppRoutes.applyFormPath);
      await tester.pumpAndSettle();
      await tester.tap(button(_en.applyReview));
      await tester.pumpAndSettle();

      // Review names the attachment, and Send waits.
      expect(find.byType(ReviewPage), findsOneWidget);
      expect(find.text(_en.applyDocumentsMissingAttachment), findsOneWidget);
      expect(
        tester.widget<AppButton>(button(_en.applySendTo(3))).onPressed,
        isNull,
      );
      verifyNever(
        () => reviewStatus(const GetDocumentsStatusParams(refresh: true)),
      );

      // "Go to My documents" pushes D.1 over Review.
      await tester.tap(button(_en.applyDocumentsGo));
      await tester.pumpAndSettle();
      expect(top(), AppRoutes.documentsPath);
      expect(find.byType(DocumentsPage), findsOneWidget);

      // Back returns to Review, which asks the server again.
      await back(tester);
      expect(top(), AppRoutes.applyReviewPath);
      expect(find.byType(DocumentsPage), findsNothing);
      expect(find.byType(ReviewPage), findsOneWidget);
      verify(
        () => reviewStatus(const GetDocumentsStatusParams(refresh: true)),
      ).called(1);
      expect(find.text(_en.applyDocumentsMissingAttachment), findsNothing);
      expect(find.text(_en.applyDocumentsGo), findsNothing);
      expect(
        tester.widget<AppButton>(button(_en.applySendTo(3))).onPressed,
        isNotNull,
      );
      // Nothing of the application was lost on the way.
      expect(app.repository.current?.count, 3);
    });
  });
}
