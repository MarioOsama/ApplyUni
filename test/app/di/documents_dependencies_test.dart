import 'package:apply_uni_app/app/di/documents_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/data/models/documents_mine_model.dart';
import 'package:apply_uni_app/features/documents/data/repositories/documents_repository_impl.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late GetIt locator;
  late _MockApiClient client;

  Future<DocumentsMineModel> mineCall() => client.get<DocumentsMineModel>(
    ApiEndpoints.documentsMine,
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
    // A scripted client in place of the network stack: no real network.
    client = _MockApiClient();
    when(mineCall).thenAnswer((_) async => const DocumentsMineModel());
    locator.registerLazySingleton<ApiClient>(() => client);
    registerDocumentsDependencies(locator);
  });

  tearDown(() => locator.reset());

  test('the data source, repository and use case resolve', () {
    expect(locator<DocumentsRemoteDataSource>(), isNotNull);
    expect(locator<DocumentsRepository>(), isA<DocumentsRepositoryImpl>());
    expect(locator<GetDocumentsStatusUseCase>(), isNotNull);
  });

  test('each is one instance for the app', () {
    expect(
      identical(
        locator<DocumentsRemoteDataSource>(),
        locator<DocumentsRemoteDataSource>(),
      ),
      isTrue,
    );
    expect(
      identical(locator<DocumentsRepository>(), locator<DocumentsRepository>()),
      isTrue,
    );
    expect(
      identical(
        locator<GetDocumentsStatusUseCase>(),
        locator<GetDocumentsStatusUseCase>(),
      ),
      isTrue,
    );
  });

  test('the use case reads the repository, which keeps the status for the '
      'session', () async {
    await locator<GetDocumentsStatusUseCase>()(
      const GetDocumentsStatusParams(),
    );
    await locator<GetDocumentsStatusUseCase>()(
      const GetDocumentsStatusParams(),
    );
    verify(mineCall).called(1);
  });

  test('the repository is a registered UserDataScope: sign-out and expiry '
      'clear it', () async {
    final useCase = locator<GetDocumentsStatusUseCase>();
    const params = GetDocumentsStatusParams();
    await useCase(params);
    verify(mineCall).called(1);

    await locator<UserDataCleaner>().signedOut();
    await useCase(params);
    verify(mineCall).called(1);

    await locator<UserDataCleaner>().sessionExpired();
    await useCase(params);
    verify(mineCall).called(1);
  });
}
