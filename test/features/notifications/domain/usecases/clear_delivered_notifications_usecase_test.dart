import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/clear_delivered_notifications_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockPush extends Mock implements PushRepository {}

/// Clearing the phone's notification area when the list opens (spec 008 T046,
/// FR-007a).
void main() {
  test('asks the push service to clear the area and succeeds', () async {
    final push = _MockPush();
    when(push.clearDelivered).thenAnswer((_) async {});

    final result = await ClearDeliveredNotificationsUseCase(push)(
      const NoParams(),
    );

    expect(result, const Right<Object, Unit>(unit));
    verify(push.clearDelivered).called(1);
  });
}
