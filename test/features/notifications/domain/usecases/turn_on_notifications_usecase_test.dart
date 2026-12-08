import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPush extends Mock implements PushRepository {}

/// "Turn on" asks when the system will still ask and opens Settings when it
/// won't (spec 008 US4, FR-019, FR-020, R15). Which case it is comes from the
/// permission the repository reports, which is tested per platform in
/// `push_repository_impl_test.dart`.
void main() {
  late _MockPush push;
  late TurnOnNotificationsUseCase useCase;

  setUp(() {
    push = _MockPush();
    when(push.openSettings).thenAnswer((_) async {});
    when(push.request).thenAnswer((_) async => NotificationPermission.granted);
    useCase = TurnOnNotificationsUseCase(push);
  });

  Future<NotificationPermission?> run() async =>
      (await useCase(const NoParams())).toNullable();

  for (final status in [
    NotificationPermission.notDetermined,
    NotificationPermission.deniedCanAsk,
  ]) {
    test('$status: shows the system question, no Settings', () async {
      when(push.status).thenAnswer((_) async => status);
      when(push.request).thenAnswer(
        (_) async => NotificationPermission.deniedSettingsOnly,
      );

      expect(await run(), NotificationPermission.deniedSettingsOnly);
      verify(push.request).called(1);
      verifyNever(push.openSettings);
    });
  }

  test('deniedSettingsOnly: opens Settings, no question; answers the '
      'status it read', () async {
    when(push.status).thenAnswer(
      (_) async => NotificationPermission.deniedSettingsOnly,
    );

    expect(await run(), NotificationPermission.deniedSettingsOnly);
    verify(push.openSettings).called(1);
    verifyNever(push.request);
  });

  test('granted: does nothing', () async {
    when(push.status).thenAnswer((_) async => NotificationPermission.granted);

    expect(await run(), NotificationPermission.granted);
    verifyNever(push.request);
    verifyNever(push.openSettings);
  });
}
