import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/get_notification_permission_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockPush extends Mock implements PushRepository {}

void main() {
  test('returns the status the repository reads, without asking', () async {
    final push = _MockPush();
    for (final status in NotificationPermission.values) {
      when(push.status).thenAnswer((_) async => status);

      expect(
        await GetNotificationPermissionUseCase(push)(const NoParams()),
        Right<Object, NotificationPermission>(status),
      );
    }
    verifyNever(push.request);
  });
}
