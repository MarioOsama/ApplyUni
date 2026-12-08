import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/cancel_pending_push_address_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockPush extends Mock implements PushRepository {}

/// The retry of a sign-out's cancel (spec 008 T042, FR-028, R7).
void main() {
  late _MockPush push;
  late CancelPendingPushAddressUseCase useCase;

  setUp(() {
    push = _MockPush();
    when(push.cancelPendingAddress).thenAnswer((_) async {});
    useCase = CancelPendingPushAddressUseCase(push);
  });

  test('a cancel is pending: it asks for the cancel', () async {
    when(() => push.hasPendingCancel).thenReturn(true);

    final result = await useCase(const NoParams());

    expect(result, const Right<Object, Unit>(unit));
    verify(push.cancelPendingAddress).called(1);
  });

  test('nothing is pending: it does nothing', () async {
    when(() => push.hasPendingCancel).thenReturn(false);

    final result = await useCase(const NoParams());

    expect(result, const Right<Object, Unit>(unit));
    verifyNever(push.cancelPendingAddress);
  });
}
