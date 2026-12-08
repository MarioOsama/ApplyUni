import 'dart:async';

import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_user_data_scope.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

class _MockFeed extends Mock implements NotificationsFeed {}

class _MockPush extends Mock implements PushRepository {}

class _MockAddress extends Mock implements PushAddressSource {}

/// What the notifications feature drops at sign-out and at expiry (spec 008
/// T041, FR-028, FR-031, R7).
void main() {
  late _MockFeed feed;
  late _MockPush push;
  late _MockAddress address;
  late NotificationsUserDataScope scope;

  setUp(() {
    feed = _MockFeed();
    push = _MockPush();
    when(push.clearDelivered).thenAnswer((_) async {});
    address = _MockAddress();
    when(address.releaseAddress).thenAnswer((_) async {});
    scope = NotificationsUserDataScope(
      feed: feed,
      push: push,
      address: address,
    );
  });

  group('sign-out', () {
    test('clears the store, clears the notification area and starts the '
        'cancel', () async {
      await scope.onSignedOut();

      verify(feed.clear).called(1);
      verify(push.clearDelivered).called(1);
      verify(address.releaseAddress).called(1);
    });

    test(
      'does not wait for the cancel (offline sign-out finishes at once)',
      () async {
        final never = Completer<void>();
        when(address.releaseAddress).thenAnswer((_) => never.future);

        await scope.onSignedOut().timeout(
          const Duration(seconds: 1),
          onTimeout: () => fail('sign-out waited for the cancel'),
        );

        verify(address.releaseAddress).called(1);
        verify(feed.clear).called(1);
        verify(push.clearDelivered).called(1);
      },
    );

    test(
      'a cancel that fails does not surface as an unhandled error',
      () async {
        when(address.releaseAddress).thenAnswer(
          (_) => Future<void>.error(StateError('address-secret')),
        );

        await expectLater(scope.onSignedOut(), completes);
        await pumpEventQueue();
      },
    );

    test('the store is cleared first, before anything that can wait', () async {
      final area = Completer<void>();
      when(push.clearDelivered).thenAnswer((_) => area.future);

      final done = scope.onSignedOut();
      await pumpEventQueue();

      verify(feed.clear).called(1);
      verify(address.releaseAddress).called(1);
      area.complete();
      await done;
    });
  });

  group('session expiry (FR-031)', () {
    test('clears the store and nothing else: the address and the area '
        'stay', () async {
      await scope.onSessionExpired();

      verify(feed.clear).called(1);
      verifyNever(push.clearDelivered);
      verifyNever(address.releaseAddress);
    });
  });

  group('through the cleaner', () {
    test('a failing scope before it does not stop it', () async {
      final cleaner = UserDataCleaner(logger: MockAppLogger())
        ..register(_Failing())
        ..register(scope);

      await cleaner.signedOut();

      verify(feed.clear).called(1);
    });
  });
}

class _Failing implements UserDataScope {
  @override
  Future<void> onSignedOut() async => throw StateError('x');

  @override
  Future<void> onSessionExpired() async => throw StateError('x');
}
