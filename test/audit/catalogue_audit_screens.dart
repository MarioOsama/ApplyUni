/// The catalogue screens and sheets (spec 005, T068), as `AuditScreen`s for
/// 002's audits: the small-screen sweep, the tap-target audit, and spec
/// 005's own `catalogue_screens_audit_test.dart`.
///
/// Each opens through the real routes, outside the guard, on the real
/// catalogue stack (data source, repository, cache, use cases, cubits) over
/// the captured fixtures, served by [CatalogueAuditServer]: no network.
/// Call [registerCatalogueAuditServices] from `setUp`, after
/// `registerAuditServices`, and [unregisterCatalogueAuditServices] first in
/// `tearDown`.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:apply_uni_app/app/dev/notifications/notifications_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_push_repository.dart';
import 'package:apply_uni_app/app/dev/notifications/notifications_preview_repository.dart';
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/notifications_guest_page.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/core/network/dio_api_client.dart';
import 'package:apply_uni_app/core/network/dio_factory.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/all_fields_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/field_results_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/universities_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_programmes_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/level_chip_row.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/clear_delivered_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../features/auth/auth_samples.dart';
import '../features/catalogue/catalogue_fixtures.dart';
import '../helpers/fake_http_client_adapter.dart';
import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';
import 'audit_screens.dart';

/// A captured university (`universities_all_200.json`, "جامعة MMU").
const int _universityId = 7;

/// The Accounting field: its smallest department id (research R5).
const int _fieldId = 1;

/// Diploma, a level of `degrees_list_200.json`.
const int _levelId = 6;

/// P.1's programme (`program_by_id_200.json`).
const int _programmeId = 23;

/// P.10: P.1's programme with every part the catalogue can hold.
const int _fullProgrammeId = 2301;

/// A programme whose university isn't in the list (spec Edge Cases).
const int _unlistedProgrammeId = 2302;

/// No such programme (`program_not_found_400.json`).
const int _missingProgrammeId = 999999;

/// No such university: not in the captured list (U.10).
const int _missingUniversityId = 9999;

/// The catalogue's scripted server for the audit, and the connectivity the
/// catalogue cubits read.
///
/// [resolve] answers each request; [hang] holds a request forever (the
/// loading states: a future that never completes leaves no timer behind).
class CatalogueAuditServer implements HttpClientAdapter {
  /// Answers every request with the captured reply.
  FakeResponse Function(RequestOptions options) resolve = capturedReply;

  /// Whether a request is held unanswered.
  bool Function(RequestOptions options) hang = (_) => false;

  /// What the catalogue cubits' connectivity check reads.
  ConnectivityStatus status = ConnectivityStatus.online;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    if (hang(options)) return Completer<ResponseBody>().future;
    return (FakeHttpClientAdapter()..enqueue(resolve(options))).fetch(
      options,
      requestStream,
      cancelFuture,
    );
  }

  @override
  void close({bool force = false}) {}

  /// The captured reply to [options]: universities, fields, levels, and
  /// programmes as a list, by university, field or level, or by id.
  static FakeResponse capturedReply(RequestOptions options) {
    final path = options.uri.path;
    final query = options.uri.queryParameters;
    bool has(String key) => query.containsKey(key);
    if (path == ApiEndpoints.universities) {
      return catalogueResponse('universities_all_200');
    }
    if (path == ApiEndpoints.departments) {
      return catalogueResponse('departments_list_200');
    }
    if (path == ApiEndpoints.degrees) {
      return catalogueResponse('degrees_list_200');
    }
    if (path == ApiEndpoints.programs) {
      return catalogueResponse(switch ((
        has('universityId'),
        has('department'),
        has('degree'),
      )) {
        (true, _, true) => 'programs_by_university_degree_200',
        (true, _, false) => 'programs_by_university_200',
        (_, true, true) => 'programs_by_department_degree_200',
        (_, true, false) => 'programs_by_department_200',
        (_, _, true) => 'programs_by_degree_200',
        _ => 'programs_page1_200',
      });
    }
    return switch (path) {
      _ when path == ApiEndpoints.program(_fullProgrammeId) => _programme(
        _fullProgrammeId,
        {
          'imageUrl': 'programs_images/audit.jpg',
          'description':
              'A two-year diploma in information and communication '
              'technology, with networks, databases, programming and a '
              'final industry project.',
          'studyMode': 'Full-time',
          'scholarshipFeePerYear':
              r'10% discount, $5,220 after the scholarship',
        },
      ),
      _ when path == ApiEndpoints.program(_unlistedProgrammeId) => _programme(
        _unlistedProgrammeId,
        {
          'university': {
            'id': 99,
            'name': 'Universiti Teknologi Kreatif Antarabangsa (UTKA)',
          },
        },
      ),
      _ when path == ApiEndpoints.program(_missingProgrammeId) =>
        catalogueResponse('program_not_found_400'),
      _ when path.startsWith('${ApiEndpoints.programs}/') => catalogueResponse(
        'program_by_id_200',
      ),
      _ => const FakeResponse(statusCode: 404),
    };
  }

  /// `program_by_id_200.json` as programme [id], with [changes].
  static FakeResponse _programme(int id, Map<String, Object?> changes) {
    final body = Map<String, Object?>.of(
      catalogueFixtureBody('program_by_id_200')! as Map<String, Object?>,
    );
    body['data'] = {
      ...(body['data']! as Map<String, Object?>),
      'id': id,
      ...changes,
    };
    return FakeResponse(
      body: jsonEncode(body),
      headers: FakeResponse.jsonHeaders,
    );
  }

  /// [name]'s reply with its `data` list emptied.
  static FakeResponse emptyList(String name) {
    final body = Map<String, Object?>.of(
      catalogueFixtureBody(name)! as Map<String, Object?>,
    );
    final data = body['data'];
    // A programme page (`{items, total, lastPage, …}`), or a plain list.
    body['data'] = data is Map<String, Object?>
        ? {...data, 'items': <Object?>[], 'total': 0, 'lastPage': 0}
        : <Object?>[];
    return FakeResponse(
      body: jsonEncode(body),
      headers: FakeResponse.jsonHeaders,
    );
  }
}

/// The server of the running audit test.
late CatalogueAuditServer catalogueAuditServer;

/// Registers the real catalogue stack over a new [catalogueAuditServer], in
/// a service-locator scope of its own (it shadows the fake Explore of
/// `registerAuditServices`).
void registerCatalogueAuditServices() {
  final server = catalogueAuditServer = CatalogueAuditServer();
  final connectivity = MockConnectivityService();
  when(
    connectivity.currentStatus,
  ).thenAnswer((_) async => ConnectivityStatus.online);
  final storage = MockSecureStorageService();
  when(storage.readToken).thenAnswer((_) async => null);
  final dio = createApiDio(
    env: Env.fromMap(const {
      'FLAVOR': 'dev',
      'API_BASE_URL': 'https://api.example.com',
    }, expected: Flavor.dev),
    connectivity: connectivity,
    secureStorage: storage,
    sessionExpired: SessionExpiredNotifier(),
    parser: const ApiResponseParser(),
    logger: MockAppLogger(),
    redactor: const Redactor(),
  )..httpClientAdapter = server;
  final getConnectivity = MockGetConnectivityStatusUseCase();
  when(
    () => getConnectivity(const NoParams()),
  ).thenAnswer((_) async => Right(server.status));

  sl
    ..pushNewScope()
    ..registerLazySingleton<ApiClient>(
      () => DioApiClient(
        dio,
        const ApiResponseParser(),
        reporter: const NoopErrorReporter(),
      ),
    )
    ..registerLazySingleton<GetConnectivityStatusUseCase>(
      () => getConnectivity,
    );
  registerCatalogueDependencies(sl);

  // The real list cubit, use cases and store, over the stub server the dev
  // previews use: no request is made. A new store per cubit, as a new
  // student's session has.
  notificationsAuditReply = NotificationsPreviewReply.list;
  sl.registerFactory<NotificationsListCubit>(() {
    final repository = NotificationsPreviewRepository(notificationsAuditReply);
    final store = NotificationsStore(repository: repository);
    return NotificationsListCubit(
      loadNotifications: LoadNotificationsUseCase(store),
      watchNotifications: WatchNotificationsUseCase(store),
      markNotificationRead: MarkNotificationReadUseCase(
        feed: store,
        repository: repository,
      ),
      clearDeliveredNotifications: const ClearDeliveredNotificationsUseCase(
        NotificationsPreviewPushRepository(),
      ),
    );
  });
}

/// Undoes [registerCatalogueAuditServices].
Future<void> unregisterCatalogueAuditServices() => sl.popScope();

/// What an entry must show once open, so an audit never passes on the
/// wrong screen.
enum _Shows {
  /// Content: no error, offline, empty or not-found state.
  content,

  /// Placeholders.
  loading,

  /// The error state with Try again.
  error,

  /// The offline state.
  offline,

  /// An empty state.
  empty,

  /// The not-found state.
  notFound,

  /// Not checked: the page's own message (G.6, G.7).
  page,
}

void _expectShows(_Shows shows, Type? page, String name) {
  if (page != null) expect(find.byType(page), findsWidgets, reason: name);
  Matcher on(_Shows state) => shows == state ? findsWidgets : findsNothing;
  if (shows == _Shows.page) return;
  if (shows == _Shows.loading) {
    expect(find.byType(AppShimmer), findsWidgets, reason: name);
    return;
  }
  expect(find.byType(AppErrorState), on(_Shows.error), reason: name);
  expect(find.byType(AppOfflineState), on(_Shows.offline), reason: name);
  expect(find.byType(NotFoundView), on(_Shows.notFound), reason: name);
  // The error, offline and not-found states are drawn on AppEmptyState.
  if (shows == _Shows.content || shows == _Shows.empty) {
    expect(find.byType(AppEmptyState), on(_Shows.empty), reason: name);
  }
}

const AuthState _guest = AuthState.guest();
const AuthState _signedIn = AuthState.authenticated(student: sampleStudent);

/// How the notifications' stub server answers the list in the running audit
/// test (spec 008, T029): the PROVISIONAL fixture's items unless an entry
/// sets another reply in `atStart`.
NotificationsPreviewReply notificationsAuditReply =
    NotificationsPreviewReply.list;

bool _isUniversityProgrammes(RequestOptions o) =>
    o.uri.path == ApiEndpoints.programs &&
    o.uri.queryParameters.containsKey('universityId');

bool _isFieldProgrammes(RequestOptions o) =>
    o.uri.path == ApiEndpoints.programs &&
    o.uri.queryParameters.containsKey('department');

FakeResponse _serverError(RequestOptions _) =>
    const FakeResponse(statusCode: 500);

/// The phone offline: the check says so, and requests fail to connect.
void _offline(CatalogueAuditServer server) => server
  ..status = ConnectivityStatus.offline
  ..resolve = (_) =>
      const FakeResponse(throwType: DioExceptionType.connectionError);

/// Opens Explore under [session], then [location] (nothing for Explore).
///
/// [atStart] scripts [catalogueAuditServer] before the app starts, and
/// [beforeOpen] once Explore is loaded, before [location] opens. A screen
/// that stays loading ([settles] false) is pumped through its first
/// frames only: its placeholders never settle. [then] runs on the open
/// screen.
AuditScreen _route(
  String name,
  String? location, {
  AuthState session = _guest,
  void Function(CatalogueAuditServer server)? atStart,
  void Function(CatalogueAuditServer server)? beforeOpen,
  bool settles = true,
  Type? page,
  _Shows shows = _Shows.content,
  Future<void> Function(WidgetTester tester, AppLocalizations l10n)? then,
}) => AuditScreen(name, (tester, layout) async {
  atStart?.call(catalogueAuditServer);
  // One router per test: rootNavigatorKey is a static GlobalKey.
  final router = AppRouter.create(
    flavor: Flavor.prod,
    errorReporter: const NoopErrorReporter(),
  );
  addTearDown(router.dispose);
  final exploreSettles = location != null || settles;
  await tester.pumpRouterApp(
    router,
    size: layout.size,
    textScale: layout.textScale,
    locale: layout.locale,
    authState: session,
    settle: exploreSettles,
  );
  if (location != null) {
    beforeOpen?.call(catalogueAuditServer);
    router.go(location);
  }
  if (settles) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(AppMotion.stateChange);
  }
  await then?.call(tester, lookupAppLocalizations(layout.locale));
  _expectShows(shows, page, name);
});

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Types [text] in U.4's field and lets the search run.
Future<void> Function(WidgetTester, AppLocalizations) _search(String text) =>
    (tester, _) async {
      expect(find.byType(UniversitiesPage), findsOneWidget);
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    };

/// Every catalogue screen and sheet: U.1–U.17, P.1–P.3, P.5 and P.7–P.10,
/// G.6–G.8 (G.4 and G.5 are the auth list's guest prompts), N.2, N.4 and
/// N.10–N.12 (the notifications list, over the PROVISIONAL fixture), the level
/// sheet, the programme not-found state and the unlisted university. P.6
/// and P.1's G.3 went with spec 006; G.3 returns with AP.6.
final List<AuditScreen> catalogueScreens = [
  _route('U.1 Explore', null, page: ExplorePage),
  _route(
    'U.2 Field results',
    AppRoutes.fieldLocation(_fieldId, levelId: _levelId),
    page: FieldResultsPage,
  ),
  _route(
    'U.3 Field results, none at the level',
    AppRoutes.fieldLocation(_fieldId, levelId: _levelId),
    beforeOpen: (server) => server.resolve = (o) => _isFieldProgrammes(o)
        ? CatalogueAuditServer.emptyList('programs_by_department_degree_200')
        : CatalogueAuditServer.capturedReply(o),
    page: FieldResultsPage,
    shows: _Shows.empty,
  ),
  _route(
    'U.4 Universities',
    AppRoutes.universitiesLocation(),
    page: UniversitiesPage,
  ),
  _route(
    'U.5 Search results',
    AppRoutes.universitiesLocation(focus: true),
    then: _search('apu'),
    page: UniversitiesPage,
  ),
  _route(
    'U.6 Search, no results',
    AppRoutes.universitiesLocation(),
    then: _search('oxford'),
    page: UniversitiesPage,
    shows: _Shows.empty,
  ),
  _route(
    'U.7 University details',
    AppRoutes.universityLocation(_universityId),
    page: UniversityDetailsPage,
  ),
  _route(
    'U.8 Explore loading',
    null,
    atStart: (server) => server.hang = (_) => true,
    settles: false,
    page: ExplorePage,
    shows: _Shows.loading,
  ),
  _route(
    'U.9 Explore error',
    null,
    atStart: (server) => server.resolve = _serverError,
    page: ExplorePage,
    shows: _Shows.error,
  ),
  _route(
    'U.9 Explore offline',
    null,
    atStart: _offline,
    page: ExplorePage,
    shows: _Shows.offline,
  ),
  _route(
    'U.10 University not found',
    AppRoutes.universityLocation(_missingUniversityId),
    page: UniversityDetailsPage,
    shows: _Shows.notFound,
  ),
  _route(
    'U.11 Empty catalogue',
    AppRoutes.universitiesLocation(),
    atStart: (server) =>
        server.resolve = (o) => o.uri.path == ApiEndpoints.universities
        ? CatalogueAuditServer.emptyList('universities_all_200')
        : CatalogueAuditServer.capturedReply(o),
    page: UniversitiesPage,
    shows: _Shows.empty,
  ),
  _route(
    'U.12 Field results error',
    AppRoutes.fieldLocation(_fieldId, levelId: _levelId),
    beforeOpen: (server) => server.resolve = _serverError,
    page: FieldResultsPage,
    shows: _Shows.error,
  ),
  _route(
    'U.13 Field results offline',
    AppRoutes.fieldLocation(_fieldId, levelId: _levelId),
    beforeOpen: _offline,
    page: FieldResultsPage,
    shows: _Shows.offline,
  ),
  _route(
    'U.14 University details loading',
    AppRoutes.universityLocation(_universityId),
    beforeOpen: (server) => server.hang = _isUniversityProgrammes,
    settles: false,
    page: UniversityDetailsPage,
    shows: _Shows.loading,
  ),
  _route(
    'U.15 University details error',
    AppRoutes.universityLocation(_universityId),
    atStart: (server) => server.resolve = _serverError,
    page: UniversityDetailsPage,
    shows: _Shows.error,
  ),
  _route(
    'U.16 University details offline',
    AppRoutes.universityLocation(_universityId),
    atStart: _offline,
    page: UniversityDetailsPage,
    shows: _Shows.offline,
  ),
  // U.17 reads what Explore cached; its error and offline states show when
  // Explore couldn't load either.
  _route(
    'U.17 All fields',
    AppRoutes.fieldsLocation(levelId: _levelId),
    page: AllFieldsPage,
  ),
  _route(
    'U.17 All fields error',
    AppRoutes.fieldsLocation(),
    atStart: (server) => server.resolve = _serverError,
    page: AllFieldsPage,
    shows: _Shows.error,
  ),
  _route(
    'U.17 All fields offline',
    AppRoutes.fieldsLocation(),
    atStart: _offline,
    page: AllFieldsPage,
    shows: _Shows.offline,
  ),
  _route(
    'level sheet (U.7)',
    AppRoutes.universityLocation(_universityId),
    then: (tester, l10n) async {
      await _tap(tester, find.byType(AppDropdownButton));
      expect(find.text(l10n.levelSheetTitle), findsOneWidget);
    },
    page: UniversityDetailsPage,
  ),
  _route(
    'P.1 Programme details',
    AppRoutes.programmeLocation(_programmeId),
    page: ProgrammeDetailsPage,
  ),
  _route(
    'P.2 Programmes at a university',
    AppRoutes.universityProgrammesLocation(_universityId, levelId: _levelId),
    page: UniversityProgrammesPage,
  ),
  // A level the student picks with nothing at it (the first open falls
  // back to every level instead).
  _route(
    'P.3 Programmes, none at the level',
    AppRoutes.universityProgrammesLocation(_universityId),
    beforeOpen: (server) => server.resolve = (o) =>
        _isUniversityProgrammes(o) &&
            o.uri.queryParameters.containsKey('degree')
        ? catalogueResponse('programs_by_university_degree_empty_200')
        : CatalogueAuditServer.capturedReply(o),
    then: (tester, _) async {
      final row = find.byType(LevelChipRow);
      final index = tester
          .widget<LevelChipRow>(row)
          .levels
          .indexWhere((level) => level.id == _levelId);
      await _tap(
        tester,
        find.descendant(of: row, matching: find.byType(AppChip)).at(index),
      );
    },
    page: UniversityProgrammesPage,
    shows: _Shows.empty,
  ),
  _route(
    'P.5 Programme loading',
    AppRoutes.programmeLocation(_programmeId),
    beforeOpen: (server) =>
        server.hang = (o) => o.uri.path == ApiEndpoints.program(_programmeId),
    settles: false,
    page: ProgrammeDetailsPage,
    shows: _Shows.loading,
  ),
  _route(
    'P.7 Programmes at a university, loading',
    AppRoutes.universityProgrammesLocation(_universityId, levelId: _levelId),
    beforeOpen: (server) => server.hang = _isUniversityProgrammes,
    settles: false,
    page: UniversityProgrammesPage,
    shows: _Shows.loading,
  ),
  _route(
    'P.8 Programmes at a university, error',
    AppRoutes.universityProgrammesLocation(_universityId, levelId: _levelId),
    beforeOpen: (server) => server.resolve = _serverError,
    page: UniversityProgrammesPage,
    shows: _Shows.error,
  ),
  _route(
    'P.9 Programmes at a university, offline',
    AppRoutes.universityProgrammesLocation(_universityId, levelId: _levelId),
    beforeOpen: _offline,
    page: UniversityProgrammesPage,
    shows: _Shows.offline,
  ),
  _route(
    'P.10 Programme, every part',
    AppRoutes.programmeLocation(_fullProgrammeId),
    page: ProgrammeDetailsPage,
  ),
  _route(
    'programme not found',
    AppRoutes.programmeLocation(_missingProgrammeId),
    page: ProgrammeDetailsPage,
    shows: _Shows.notFound,
  ),
  _route(
    'programme at an unlisted university',
    AppRoutes.programmeLocation(_unlistedProgrammeId),
    page: ProgrammeDetailsPage,
  ),
  _route(
    'G.6 Notifications, guest',
    AppRoutes.notificationsPath,
    page: NotificationsGuestPage,
    shows: _Shows.page,
  ),
  _route(
    'ST.2 Profile, guest',
    AppTab.profile.path,
    page: GuestSettingsPage,
    shows: _Shows.page,
  ),
  _route(
    'G.8 Language sheet',
    AppTab.profile.path,
    then: (tester, l10n) async {
      await _tap(
        tester,
        find.byWidgetPredicate(
          (w) => w is AppListRow && w.title == l10n.languageRowLabel,
        ),
      );
      expect(find.text(l10n.settingsLanguageSheetNote), findsOneWidget);
    },
    page: GuestSettingsPage,
    shows: _Shows.page,
  ),
  _notifications('N.2 Notifications', NotificationsPreviewReply.list),
  _notifications(
    'N.4 Notifications empty',
    NotificationsPreviewReply.empty,
    shows: _Shows.empty,
  ),
  _notifications(
    'N.10 Notifications loading',
    NotificationsPreviewReply.never,
    settles: false,
    shows: _Shows.loading,
  ),
  _notifications(
    'N.11 Notifications error',
    NotificationsPreviewReply.serverError,
    shows: _Shows.page,
    then: (tester, l10n) async =>
        expect(find.text(l10n.catalogueErrorTitle), findsOneWidget),
  ),
  _notifications(
    'N.12 Notifications offline',
    NotificationsPreviewReply.noConnection,
    shows: _Shows.page,
    then: (tester, l10n) async =>
        expect(find.text(l10n.notificationsOfflineTitle), findsOneWidget),
  ),
];

/// The student's notifications (N.2, N.4, N.10 – N.12) with the stub server
/// answering [reply].
AuditScreen _notifications(
  String name,
  NotificationsPreviewReply reply, {
  bool settles = true,
  _Shows shows = _Shows.content,
  Future<void> Function(WidgetTester tester, AppLocalizations l10n)? then,
}) => _route(
  name,
  AppRoutes.notificationsPath,
  session: _signedIn,
  atStart: (_) => notificationsAuditReply = reply,
  settles: settles,
  page: NotificationsPage,
  shows: shows,
  then: then,
);
