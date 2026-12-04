import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/request_notification_permission_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockPush extends Mock implements PushRepository {}

void main() {
  test('shows the system question once and returns the answer', () async {
    final push = _MockPush();
    when(push.request).thenAnswer(
      (_) async => NotificationPermission.deniedCanAsk,
    );

    expect(
      await RequestNotificationPermissionUseCase(push)(const NoParams()),
      const Right<Object, NotificationPermission>(
        NotificationPermission.deniedCanAsk,
      ),
    );
    verify(push.request).called(1);
    verifyNever(push.openSettings);
  });
}
