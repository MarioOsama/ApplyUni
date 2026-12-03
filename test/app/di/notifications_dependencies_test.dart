import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/notifications_dependencies.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/unavailable_push_messaging_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_push_messaging_data_source.dart';

void main() {
  late GetIt locator;
  late Env env;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    locator = GetIt.asNewInstance();
    env = Env.fromMap(const {
      'FLAVOR': 'dev',
      'API_BASE_URL': 'https://api.example.com',
    }, expected: Flavor.dev);
    registerCoreDependencies(
      locator,
      env,
      await SharedPreferences.getInstance(),
    );
    registerNetworkDependencies(locator, env);
  });

  tearDown(() => locator.reset());

  group('registerNotificationsDependencies', () {
    test('resolves the data sources, the repository and the store with the '
        'unavailable push service', () {
      registerNotificationsDependencies(
        locator,
        pushDataSource: const UnavailablePushMessagingDataSource(),
      );

      expect(
        locator<PushMessagingDataSource>(),
        isA<UnavailablePushMessagingDataSource>(),
      );
      expect(
        locator<NotificationsRemoteDataSource>(),
        isA<NotificationsRemoteDataSource>(),
      );
      expect(
        locator<NotificationsRepository>(),
        isA<NotificationsRepositoryImpl>(),
      );
      expect(locator<NotificationsStore>(), isA<NotificationsStore>());
    });

    test('registers the push service it is given', () {
      final fake = FakePushMessagingDataSource();
      registerNotificationsDependencies(locator, pushDataSource: fake);

      expect(locator<PushMessagingDataSource>(), same(fake));
    });

    test('the store and the repository are one instance for the app', () {
      registerNotificationsDependencies(
        locator,
        pushDataSource: FakePushMessagingDataSource(),
      );

      expect(
        locator<NotificationsStore>(),
        same(locator<NotificationsStore>()),
      );
      expect(
        locator<NotificationsRepository>(),
        same(locator<NotificationsRepository>()),
      );
    });
  });

  group('configureDependencies', () {
    test('registers the notifications with the unavailable push service '
        'unless one is given', () async {
      addTearDown(sl.reset);
      await configureDependencies(env);

      expect(
        sl<PushMessagingDataSource>(),
        isA<UnavailablePushMessagingDataSource>(),
      );
      expect(sl<NotificationsStore>(), same(sl<NotificationsStore>()));
    });

    test('takes the push service as an override', () async {
      addTearDown(sl.reset);
      final fake = FakePushMessagingDataSource();
      await configureDependencies(env, pushDataSource: fake);

      expect(sl<PushMessagingDataSource>(), same(fake));
    });
  });
}
