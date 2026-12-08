import 'package:apply_uni_app/core/storage/preferences_service_impl.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/data/repositories/push_repository_impl.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/cancel_pending_push_address_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_push_messaging_data_source.dart';
import '../../../../helpers/mocks.dart';

const _old = 'old-address-secret';
const _fresh = 'fresh-address-secret';

/// The "cancel owed" flag across app restarts (spec 008 R7, FR-028, FR-031),
/// over the real preferences: a new repository over the same store is the
/// app starting again.
void main() {
  late FakePushMessagingDataSource source;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    source = FakePushMessagingDataSource()
      ..address = _old
      ..addressAfterDelete = _fresh;
  });

  tearDown(() => source.dispose());

  // The app starting: a new repository, prepared, as bootstrap does.
  Future<PushRepositoryImpl> start() async {
    final repository = PushRepositoryImpl(
      source: source,
      preferences: PreferencesServiceImpl(prefs),
      logger: MockAppLogger(),
    );
    addTearDown(repository.dispose);
    await repository.prepare();
    return repository;
  }

  test(
    'expiry then restart: nothing owed, so nothing is cancelled (FR-031)',
    () async {
      final signedIn = await start();
      // A sign-in that carried the address; then the session expires, which
      // touches nothing here.
      await signedIn.markAddressInUse();

      final restarted = await start();
      await CancelPendingPushAddressUseCase(restarted)(const NoParams());

      expect(restarted.hasPendingCancel, isFalse);
      expect(source.deleteAddressCalls, 0);
      expect(prefs.getBool(PreferencesServiceImpl.pushAddressInUseKey), isTrue);
    },
  );

  test('sign-out with a failing delete, then restart: retried until it '
      'works, then stops', () async {
    final signedIn = await start();
    await signedIn.markAddressInUse();
    source.deleteAddressError = Exception('offline');
    await signedIn.releaseAddress();
    expect(prefs.getBool(PreferencesServiceImpl.pushCancelOwedKey), isTrue);

    final restarted = await start();
    final retry = CancelPendingPushAddressUseCase(restarted);
    expect(restarted.hasPendingCancel, isTrue);

    // Still offline: retried, still owed.
    await retry(const NoParams());
    expect(source.deleteAddressCalls, 2);
    expect(restarted.hasPendingCancel, isTrue);

    // Back online: the retry works and the debt is gone.
    source.deleteAddressError = null;
    await retry(const NoParams());
    await pumpEventQueue();
    expect(source.deleteAddressCalls, 3);
    expect(restarted.hasPendingCancel, isFalse);
    expect(prefs.getBool(PreferencesServiceImpl.pushCancelOwedKey), isFalse);
    expect(prefs.getBool(PreferencesServiceImpl.pushAddressInUseKey), isFalse);

    // Stopped: further triggers do nothing.
    await retry(const NoParams());
    expect(source.deleteAddressCalls, 3);
    expect((await start()).hasPendingCancel, isFalse);
  });

  test('sign-out that succeeds: nothing owed, even after a restart', () async {
    final signedIn = await start();
    await signedIn.markAddressInUse();

    await signedIn.releaseAddress();
    await pumpEventQueue();

    expect(source.deleteAddressCalls, 1);
    expect(prefs.getBool(PreferencesServiceImpl.pushCancelOwedKey), isFalse);
    expect((await start()).hasPendingCancel, isFalse);
  });
}
