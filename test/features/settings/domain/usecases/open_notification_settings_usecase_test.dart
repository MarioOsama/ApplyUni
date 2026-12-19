import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_notification_settings_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPush extends Mock implements PushRepository {}

/// The Notifications row's tap (spec 009 T069, FR-046, research R13).
void main() {
  late _MockPush push;
  late OpenNotificationSettingsUseCase useCase;

  setUp(() {
    push = _MockPush();
    useCase = OpenNotificationSettingsUseCase(push);
  });

  test(
    "opens the phone's notification settings through 008's contract",
    () async {
      when(() => push.openSettings()).thenAnswer((_) async {});

      final result = await useCase(const NoParams());

      expect(result.isRight(), isTrue);
      verify(() => push.openSettings()).called(1);
    },
  );

  test(
    'a phone that refuses to open it changes nothing, and never throws',
    () async {
      when(() => push.openSettings()).thenThrow(Exception('refused'));

      final result = await useCase(const NoParams());

      expect(result.isRight(), isTrue);
    },
  );
}
