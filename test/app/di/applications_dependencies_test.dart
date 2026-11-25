import 'package:apply_uni_app/app/di/applications_dependencies.dart';
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/features/applications/data/datasources/applications_remote_data_source.dart';
import 'package:apply_uni_app/features/applications/data/models/my_applications_model.dart';
import 'package:apply_uni_app/features/applications/data/repositories/applications_repository_impl.dart';
import 'package:apply_uni_app/features/applications/domain/repositories/applications_repository.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/watch_applications_changes_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late GetIt locator;
  late _MockApiClient client;

  Future<MyApplicationsModel> mineCall() => client.get<MyApplicationsModel>(
    ApiEndpoints.applicationMine,
    parse: any(named: 'parse'),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    locator = GetIt.asNewInstance();
    final env = Env.fromMap(const {
      'FLAVOR': 'dev',
      'API_BASE_URL': 'https://api.example.com',
    }, expected: Flavor.dev);
    registerCoreDependencies(
      locator,
      env,
      await SharedPreferences.getInstance(),
    );
    registerConnectivityDependencies(locator);
    // A scripted client in place of the network stack: no real network.
    client = _MockApiClient();
    when(mineCall).thenAnswer((_) async => const MyApplicationsModel());
    locator.registerLazySingleton<ApiClient>(() => client);
    // The labels use case reads the catalogue's contract.
    registerCatalogueDependencies(locator);
    registerApplicationsDependencies(locator);
  });

  tearDown(() => locator.reset());

  test('the data source, repository and use cases resolve', () {
    expect(locator<ApplicationsRemoteDataSource>(), isNotNull);
    expect(
      locator<ApplicationsRepository>(),
      isA<ApplicationsRepositoryImpl>(),
    );
    expect(locator<GetApplicationsUseCase>(), isNotNull);
    expect(locator<WatchApplicationsChangesUseCase>(), isNotNull);
    expect(locator<GetApplicationLabelsUseCase>(), isNotNull);
    expect(locator<GetApplicationUseCase>(), isNotNull);
    expect(locator<GetUniversityRowsUseCase>(), isNotNull);
  });

  test('each is one instance for the app', () {
    expect(
      identical(
        locator<ApplicationsRemoteDataSource>(),
        locator<ApplicationsRemoteDataSource>(),
      ),
      isTrue,
    );
    expect(
      identical(
        locator<ApplicationsRepository>(),
        locator<ApplicationsRepository>(),
      ),
      isTrue,
    );
    expect(
      identical(
        locator<GetApplicationsUseCase>(),
        locator<GetApplicationsUseCase>(),
      ),
      isTrue,
    );
  });

  test("one application's use cases are one instance for the app", () {
    expect(
      identical(
        locator<GetApplicationUseCase>(),
        locator<GetApplicationUseCase>(),
      ),
      isTrue,
    );
    expect(
      identical(
        locator<GetUniversityRowsUseCase>(),
        locator<GetUniversityRowsUseCase>(),
      ),
      isTrue,
    );
  });

  test("one application's cubit is a factory and asks nothing until load", () {
    final a = locator<ApplicationDetailsCubit>();
    final b = locator<ApplicationDetailsCubit>();
    addTearDown(a.close);
    addTearDown(b.close);

    expect(identical(a, b), isFalse);
    expect(a.state, const ApplicationDetailsState.loading());
    verifyNever(mineCall);
  });

  test('the cubit is a factory: each ask is a new, separate cubit', () async {
    final a = locator<ApplicationsCubit>();
    final b = locator<ApplicationsCubit>();
    addTearDown(a.close);
    addTearDown(b.close);

    expect(identical(a, b), isFalse);
    // Nothing is read until the page calls load().
    verifyNever(mineCall);
  });

  test(
    'the repository is in the cleaner: signing out drops the list',
    () async {
      await locator<GetApplicationsUseCase>()(const GetApplicationsParams());
      await locator<GetApplicationsUseCase>()(const GetApplicationsParams());
      // The second read came from memory.
      verify(mineCall).called(1);

      await locator<UserDataCleaner>().signedOut();
      await locator<GetApplicationsUseCase>()(const GetApplicationsParams());

      // Dropped on sign-out, so the next student's read goes to the server.
      verify(mineCall).called(1);
    },
  );

  test('the cleaner also drops it when the session expires', () async {
    await locator<GetApplicationsUseCase>()(const GetApplicationsParams());
    verify(mineCall).called(1);

    await locator<UserDataCleaner>().sessionExpired();
    await locator<GetApplicationsUseCase>()(const GetApplicationsParams());

    verify(mineCall).called(1);
  });

  test('a send tells the repository, which marks the list stale', () async {
    await locator<GetApplicationsUseCase>()(const GetApplicationsParams());
    verify(mineCall).called(1);

    locator<ApplicationsChangedNotifier>().notify();
    await Future<void>.delayed(Duration.zero);
    await locator<GetApplicationsUseCase>()(const GetApplicationsParams());

    // Stale after the send: read again, not served from memory.
    verify(mineCall).called(1);
  });
}
