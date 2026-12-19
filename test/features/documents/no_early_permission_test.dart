// US8 #1 (spec 007, T053): no permission is asked at launch, or on opening
// Applications, Profile or My documents. Camera and photo access are asked
// only when the student taps a source (FR-024), inside `FilePreparer`.
//
// The real router is pumped as a signed-in student with a picker that fails
// the test when called, and the platform channels of `image_picker` and
// `file_picker` record every message they get.
import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/auth_guard.dart';
import 'package:apply_uni_app/app/router/auth_refresh.dart';
import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/cancel_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/discard_picked_file_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/dismiss_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/pick_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/retry_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/start_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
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

class _MockWatchStatus extends Mock implements WatchDocumentsStatusUseCase {}

class _MockWatchUploads extends Mock implements WatchUploadsUseCase {}

class _MockRetry extends Mock implements RetryUploadUseCase {}

class _MockCancel extends Mock implements CancelUploadUseCase {}

class _MockDismiss extends Mock implements DismissUploadUseCase {}

class _MockDelete extends Mock implements DeleteDocumentUseCase {}

class _MockStart extends Mock implements StartUploadUseCase {}

class _MockSettings extends Mock implements AppSettingsOpener {}

class _MockDocumentsRepository extends Mock implements DocumentsRepository {}

class _MockUploads extends Mock implements DocumentUploads {}

/// A picker that fails the test the moment anything asks it for a file.
class _ForbiddenPicker implements DocumentPicker {
  @override
  Future<PickResult> pick(
    PickSource source,
    DocumentType type, {
    Set<String> takenNames = const {},
  }) => throw TestFailure('The picker was asked for a file: ${source.name}');

  @override
  Future<void> discard(PickedFile file) =>
      throw TestFailure('A picked file was discarded');
}

/// The channels `image_picker` (both platforms' Pigeon channels and the
/// method channel) and `file_picker` talk to the platform on.
const _methodChannels = [
  'plugins.flutter.io/image_picker',
  'miguelruivo.flutter.plugins.filepicker',
];

const _pigeonChannels = [
  'dev.flutter.pigeon.image_picker_android.ImagePickerApi.pickImages',
  'dev.flutter.pigeon.image_picker_android.ImagePickerApi.pickMedia',
  'dev.flutter.pigeon.image_picker_android.ImagePickerApi.pickVideos',
  'dev.flutter.pigeon.image_picker_android.ImagePickerApi.retrieveLostResults',
  'dev.flutter.pigeon.image_picker_ios.ImagePickerApi.pickImage',
  'dev.flutter.pigeon.image_picker_ios.ImagePickerApi.pickMedia',
  'dev.flutter.pigeon.image_picker_ios.ImagePickerApi.pickMultiImage',
  'dev.flutter.pigeon.image_picker_ios.ImagePickerApi.pickMultiVideo',
  'dev.flutter.pigeon.image_picker_ios.ImagePickerApi.pickVideo',
];

void main() {
  late AuthBloc authBloc;
  late GoRouter router;
  late List<String> platformCalls;
  late _MockSettings settings;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetDocumentsStatusParams());
  });

  setUp(() {
    registerFakeProfile();
    platformCalls = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in _methodChannels) {
      messenger.setMockMethodCallHandler(MethodChannel(name), (call) async {
        platformCalls.add('$name:${call.method}');
        return null;
      });
    }
    for (final name in _pigeonChannels) {
      messenger.setMockMessageHandler(name, (message) async {
        platformCalls.add(name);
        return null;
      });
    }
    addTearDown(() {
      for (final name in _methodChannels) {
        messenger.setMockMethodCallHandler(MethodChannel(name), null);
      }
      for (final name in _pigeonChannels) {
        messenger.setMockMessageHandler(name, null);
      }
    });

    final connectivityCubit = MockConnectivityCubit();
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
    registerFakeExplore();
    registerNoApplications();

    final getStatus = _MockGetStatus();
    when(
      () => getStatus(any()),
    ).thenAnswer((_) async => const Right(DocumentsStatus(complete: false)));
    final statusChanges = StreamController<DocumentsStatus>.broadcast();
    addTearDown(statusChanges.close);
    final watchStatus = _MockWatchStatus();
    when(() => watchStatus(any())).thenAnswer((_) => statusChanges.stream);
    final watchUploads = _MockWatchUploads();
    when(
      () => watchUploads(any()),
    ).thenAnswer((_) => Stream.value(const <UploadJob>[]));
    final watchConnectivity = MockWatchConnectivityUseCase();
    when(
      () => watchConnectivity(any()),
    ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
    final getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    settings = _MockSettings();
    final picker = _ForbiddenPicker();
    final pickRepository = _MockDocumentsRepository();
    when(pickRepository.getStatus).thenAnswer(
      (_) async => const Right(DocumentsStatus(complete: false)),
    );
    final pickUploads = _MockUploads();
    when(() => pickUploads.currentJobs).thenReturn(const []);

    sl
      ..registerLazySingleton<AppSettingsOpener>(() => settings)
      ..registerFactory<DocumentsCubit>(
        () => DocumentsCubit(
          getStatus: getStatus,
          watchStatus: watchStatus,
          watchUploads: watchUploads,
          retryUpload: _MockRetry(),
          cancelUpload: _MockCancel(),
          dismissUpload: _MockDismiss(),
          deleteDocument: _MockDelete(),
          watchConnectivity: watchConnectivity,
          getConnectivity: getConnectivity,
        ),
      )
      ..registerFactory<UploadFlowCubit>(
        () => UploadFlowCubit(
          pickDocument: PickDocumentUseCase(
            picker: picker,
            documents: pickRepository,
            uploads: pickUploads,
          ),
          startUpload: _MockStart(),
          discardPickedFile: DiscardPickedFileUseCase(picker),
        ),
      )
      ..registerFactory<DocumentsSummaryCubit>(
        () => DocumentsSummaryCubit(
          getStatus: getStatus,
          watchStatus: watchStatus,
        ),
      );
    registerFakeSignIn(sl);
  });

  tearDown(sl.reset);

  Future<void> pumpRouter(WidgetTester tester) async {
    authBloc = testAuthBloc(
      const AuthState.authenticated(student: sampleStudent),
    );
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

  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  testWidgets('launching, then opening Applications, Profile and My '
      'documents asks for no access and calls no picker', (tester) async {
    await pumpRouter(tester);
    expect(platformCalls, isEmpty, reason: 'at launch');

    await go(tester, AppRoutes.applicationsPath);
    expect(find.byType(ApplicationsPage), findsOneWidget);
    expect(platformCalls, isEmpty, reason: 'on Applications');

    await go(tester, AppRoutes.profilePath);
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(platformCalls, isEmpty, reason: 'on Profile');

    await go(tester, AppRoutes.documentsPath);
    expect(find.byType(DocumentsPage), findsOneWidget);
    expect(platformCalls, isEmpty, reason: 'on My documents (D.1)');

    // Nothing opened Settings either: there was nothing to explain.
    verifyZeroInteractions(settings);
  });

  testWidgets('the guard channels do record: a message on one is seen', (
    tester,
  ) async {
    // Proves the test can fail: a call on a watched channel is recorded.
    await const MethodChannel(
      'miguelruivo.flutter.plugins.filepicker',
    ).invokeMethod<void>('any');
    expect(platformCalls, ['miguelruivo.flutter.plugins.filepicker:any']);
  });
}
