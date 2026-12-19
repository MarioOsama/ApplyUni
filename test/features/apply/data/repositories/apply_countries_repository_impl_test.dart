import 'dart:async' show Completer;

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/data/datasources/apply_remote_data_source.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_country_model.dart';
import 'package:apply_uni_app/features/apply/data/repositories/apply_countries_repository_impl.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../apply_fixtures.dart';

class _MockRemote extends Mock implements ApplyRemoteDataSource {}

const _egypt = ApplyCountryModel(id: 'EG', name: 'EGYPT');

void main() {
  late _MockRemote remote;
  late MockAppLogger logger;
  late ApplyCountriesRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    logger = MockAppLogger();
    repository = ApplyCountriesRepositoryImpl(remote: remote, logger: logger);
  });

  List<ApplyCountry>? rightOf(Either<Failure, List<ApplyCountry>> result) =>
      result.toNullable();

  test('success: the entities of countries_200, in the server order', () async {
    final models = ApplyCountryModel.listFromData(
      (applyFixtureBody('countries_200')! as Map<String, Object?>)['data'],
    );
    when(() => remote.getCountries()).thenAnswer((_) async => models);
    final list = rightOf(await repository.getCountries());
    expect(list, hasLength(239));
    expect(list!.first, const ApplyCountry(code: 'AD', serverName: 'ANDORRA'));
    expect(list.last.code, 'ZW');
  });

  test('an empty answer is an empty list, not a failure', () async {
    when(() => remote.getCountries()).thenAnswer((_) async => const []);
    expect(rightOf(await repository.getCountries()), isEmpty);
  });

  group('each failure is mapped, never thrown', () {
    for (final (name, error, expected) in <(String, Object, Failure)>[
      ('offline', const NetworkException(), const Failure.network()),
      ('timeout', const TimeoutException(), const Failure.timeout()),
      ('401', const UnauthorizedException(), const Failure.unauthorized()),
      (
        '500',
        const ServerException(500, null),
        const Failure.server(statusCode: 500),
      ),
      ('anything else', StateError('x'), const Failure.unknown()),
    ]) {
      test(name, () async {
        when(() => remote.getCountries()).thenThrow(error);
        expect(
          await repository.getCountries(),
          Left<Failure, List<ApplyCountry>>(expected),
        );
      });
    }
  });

  test('a cache hit: the second call does not ask the server', () async {
    when(() => remote.getCountries()).thenAnswer((_) async => [_egypt]);
    await repository.getCountries();
    final second = await repository.getCountries();
    expect(rightOf(second), hasLength(1));
    verify(() => remote.getCountries()).called(1);
  });

  test('a failed load is not kept: the next call asks again', () async {
    when(
      () => remote.getCountries(),
    ).thenAnswer((_) => Future.error(const NetworkException()));
    expect((await repository.getCountries()).isLeft(), isTrue);
    when(() => remote.getCountries()).thenAnswer((_) async => [_egypt]);
    expect(rightOf(await repository.getCountries()), hasLength(1));
    verify(() => remote.getCountries()).called(2);
  });

  test('concurrent calls share one request', () async {
    final completer = Completer<List<ApplyCountryModel>>();
    when(() => remote.getCountries()).thenAnswer((_) => completer.future);
    final a = repository.getCountries();
    final b = repository.getCountries();
    completer.complete([_egypt]);
    expect(rightOf(await a), hasLength(1));
    expect(rightOf(await b), hasLength(1));
    verify(() => remote.getCountries()).called(1);
  });

  test('sign-out drops the list: the next call asks again', () async {
    when(() => remote.getCountries()).thenAnswer((_) async => [_egypt]);
    await repository.getCountries();
    await repository.onSignedOut();
    await repository.getCountries();
    verify(() => remote.getCountries()).called(2);
  });

  test('a request in flight at sign-out is not kept', () async {
    final completer = Completer<List<ApplyCountryModel>>();
    when(() => remote.getCountries()).thenAnswer((_) => completer.future);
    final pending = repository.getCountries();
    await repository.onSignedOut();
    completer.complete([_egypt]);
    await pending;
    when(() => remote.getCountries()).thenAnswer((_) async => [_egypt]);
    await repository.getCountries();
    verify(() => remote.getCountries()).called(2);
  });

  test('session expiry keeps the list', () async {
    when(() => remote.getCountries()).thenAnswer((_) async => [_egypt]);
    await repository.getCountries();
    await repository.onSessionExpired();
    expect(rightOf(await repository.getCountries()), hasLength(1));
    verify(() => remote.getCountries()).called(1);
  });

  test('only the exception type is logged', () async {
    when(() => remote.getCountries()).thenThrow(const NetworkException());
    await repository.getCountries();
    final logged = verify(() => logger.warning(captureAny())).captured.join();
    expect(logged, 'Countries failed: NetworkException');
  });
}
