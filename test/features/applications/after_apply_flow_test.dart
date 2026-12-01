// After a send, the student lands on their applications (spec 007 US3, T050,
// SC-002), on the app's real router and shell.
//
// The chain between the send and the list is real: `ApplyRepositoryImpl`
// tells the core notifier on a 200, `ApplicationsRepositoryImpl` marks its
// copy stale and emits, and the shell's `ApplicationsCubit` reloads. Only the
// two remote data sources are faked, and the faked server answers
// `Application/mine` with the new application first, as the real one does.
//
// The flow starts where the other apply tests start: a prepared selection of
// three universities on Explore, then the form, Review and Send.
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/data/datasources/applications_remote_data_source.dart';
import 'package:apply_uni_app/features/applications/data/models/application_department_model.dart';
import 'package:apply_uni_app/features/applications/data/models/application_item_model.dart';
import 'package:apply_uni_app/features/applications/data/models/application_model.dart';
import 'package:apply_uni_app/features/applications/data/models/my_applications_model.dart';
import 'package:apply_uni_app/features/applications/data/repositories/applications_repository_impl.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/watch_applications_changes_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_card.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:apply_uni_app/features/apply/data/models/submit_application_response_model.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_repository_impl.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/submit_application_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/application_sent_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/apply_flow_harness.dart';
import '../../helpers/mocks.dart';
import '../auth/auth_samples.dart';
import 'applications_mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// `Application/mine` as the server answers it: what the student has sent,
/// newest first. [send] is what a 200 from `Application/apply` leaves
/// behind.
class _FakeServer {
  final List<ApplicationModel> applications = [_application(7, '2026-11-20')];

  /// How many times the list was asked for.
  int mineCalls = 0;

  /// How many sends it took.
  int sends = 0;

  void send() {
    sends++;
    applications.insert(0, _application(7 + sends, '2026-11-26'));
  }

  static ApplicationModel _application(int id, String day) => ApplicationModel(
    applicationId: id,
    department: const ApplicationDepartmentModel(id: 1),
    createdDate: '${day}T09:00:00',
    items: const [
      ApplicationItemModel(
        programId: 29,
        universityId: 1,
        programName: 'Diploma in Accounting',
        universityName: 'APU',
      ),
    ],
  );
}

class _FakeApplicationsRemote extends Fake
    implements ApplicationsRemoteDataSource {
  _FakeApplicationsRemote(this._server);

  final _FakeServer _server;

  @override
  Future<MyApplicationsModel> getMine() async {
    _server.mineCalls++;
    return MyApplicationsModel(applications: [..._server.applications]);
  }
}

class _FakeApplyRemote extends Fake implements ApplyRemoteDataSource {
  _FakeApplyRemote(this._server);

  final _FakeServer _server;

  @override
  Future<SubmitApplicationResponseModel> submit(
    ApplyRequestModel request,
  ) async {
    _server.send();
    return SubmitApplicationResponseModel(
      applicationId: _server.applications.first.applicationId,
    );
  }
}

void main() {
  late ApplyFlowHarness app;
  late _FakeServer server;
  late ApplicationsChangedNotifier notifier;
  late ApplicationsRepositoryImpl applicationsRepository;

  setUp(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetApplicationLabelsParams(departmentId: 1));
    app = ApplyFlowHarness()..setUp();
    server = _FakeServer();
    notifier = ApplicationsChangedNotifier();
    final logger = MockAppLogger();
    final connectivity = MockGetConnectivityStatusUseCase();
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    final labels = MockGetApplicationLabelsUseCase();
    when(
      () => labels(any()),
    ).thenAnswer((_) async => const Right(ApplicationLabels.none));

    // The real chain: apply's repository → the notifier → applications'
    // repository → the shell's cubit.
    applicationsRepository = ApplicationsRepositoryImpl(
      remote: _FakeApplicationsRemote(server),
      notifier: notifier,
      logger: logger,
    );
    app.submitApplication = SubmitApplicationUseCase(
      ApplyRepositoryImpl(
        remote: _FakeApplyRemote(server),
        logger: logger,
        applicationsChanged: notifier,
      ),
      connectivity,
    );
    sl.registerFactory<ApplicationsCubit>(
      () => ApplicationsCubit(
        getApplications: GetApplicationsUseCase(applicationsRepository),
        watchChanges: WatchApplicationsChangesUseCase(applicationsRepository),
        getLabels: labels,
        getConnectivity: connectivity,
      ),
    );
  });

  tearDown(() async {
    await applicationsRepository.dispose();
    await notifier.dispose();
    await sl.reset();
  });

  Future<void> pumpSignedIn(WidgetTester tester) {
    app.startSelection();
    return app.pump(
      tester,
      initial: const AuthState.authenticated(student: sampleStudent),
    );
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(AppTabBar),
    matching: find.text(label),
  );

  /// From Explore, with the selection in place: the form, Review, Send, and
  /// the Sent screen (AP.13).
  Future<void> sendFromExplore(WidgetTester tester) async {
    await tester.tap(find.byType(SelectionBar));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, _en.applyContinue(3)));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, _en.applyReview));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewPage), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, _en.applySendTo(3)));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationSentPage), findsOneWidget);
    expect(app.location, AppRoutes.applySentPath);
  }

  List<int> cardIds(WidgetTester tester) => [
    for (final card in tester.widgetList<ApplicationCard>(
      find.byType(ApplicationCard),
    ))
      card.application.id,
  ];

  testWidgets('send → AP.13 → "Go to Applications" → the Applications tab '
      'shows the new application first, asked for once', (tester) async {
    await pumpSignedIn(tester);
    expect(server.mineCalls, 0);

    await sendFromExplore(tester);
    expect(server.sends, 1);
    // Nothing reads the list before the tab is opened.
    expect(server.mineCalls, 0);

    await tester.tap(
      find.widgetWithText(AppButton, _en.applyGoToApplications),
    );
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.applicationsPath);
    expect(find.byType(ApplicationsPage), findsOneWidget);
    expect(cardIds(tester), [8, 7]);
    expect(server.mineCalls, 1);

    // No reload loop: nothing else asks.
    await tester.pump(const Duration(seconds: 5));
    expect(server.mineCalls, 1);
  });

  testWidgets('the list loaded earlier → send → "Keep exploring" → reopen '
      'the tab: reloaded with the new application, with no pull (SC-002), '
      'once per send', (tester) async {
    await pumpSignedIn(tester);

    await tester.tap(tab(_en.tabApplications));
    await tester.pumpAndSettle();
    expect(cardIds(tester), [7]);
    expect(server.mineCalls, 1);

    await tester.tap(tab(_en.tabExplore));
    await tester.pumpAndSettle();
    await sendFromExplore(tester);

    await tester.tap(find.widgetWithText(AppButton, _en.applyKeepExploring));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.explorePath);

    await tester.tap(tab(_en.tabApplications));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.applicationsPath);
    expect(cardIds(tester), [8, 7]);
    // One more request for the one change, and not a pull: the copy was
    // marked stale by the send, so the tab read it again when it opened.
    expect(server.mineCalls, 2);
    await tester.pump(const Duration(seconds: 5));
    expect(server.mineCalls, 2);
  });

  test('a cubit that is already showing the list reloads by itself when '
      'a send is told, once, over the same chain (T024)', () async {
    final cubit = sl<ApplicationsCubit>();
    addTearDown(cubit.close);
    await cubit.load();
    expect((cubit.state as ApplicationsLoaded).items.map((a) => a.id), [7]);
    expect(server.mineCalls, 1);

    final sent = await app.submitApplication!(
      ApplyParams(
        fullName: 'Test Student',
        phoneE164: '+201012345678',
        departmentId: 1,
        countryCode: 'EG',
        items: const [ApplyItem(programmeId: 29, universityId: 1)],
      ),
    );
    expect(sent.isRight(), isTrue);
    // Let the reload's answer land.
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    final state = cubit.state as ApplicationsLoaded;
    expect(state.items.map((a) => a.id), [8, 7]);
    expect(state.refreshing, isFalse);
    expect(server.mineCalls, 2);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(server.mineCalls, 2);
  });
}
