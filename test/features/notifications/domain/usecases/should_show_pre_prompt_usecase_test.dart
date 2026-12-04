import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/should_show_pre_prompt_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPush extends Mock implements PushRepository {}

/// When N.6 is due (spec 008 US4, FR-017, FR-018): signed in, the flag unset,
/// permission not granted.
void main() {
  late _MockPush push;
  late ShouldShowPrePromptUseCase useCase;
  var shown = false;
  var status = NotificationPermission.notDetermined;

  setUp(() {
    shown = false;
    status = NotificationPermission.notDetermined;
    push = _MockPush();
    when(push.isPrePromptShown).thenAnswer((_) async => shown);
    when(push.status).thenAnswer((_) async => status);
    useCase = ShouldShowPrePromptUseCase(push);
  });

  Future<bool?> run({required bool signedIn}) async => (await useCase(
    ShouldShowPrePromptParams(signedIn: signedIn),
  )).toNullable();

  test('a signed-in student, flag unset, never asked: due', () async {
    expect(await run(signedIn: true), isTrue);
  });

  for (final denied in [
    NotificationPermission.deniedCanAsk,
    NotificationPermission.deniedSettingsOnly,
  ]) {
    test('$denied: still due (the sheet explains before the question or '
        'Settings)', () async {
      status = denied;

      expect(await run(signedIn: true), isTrue);
    });
  }

  test('not signed in (a guest): never, and nothing is read', () async {
    expect(await run(signedIn: false), isFalse);
    verifyNever(push.isPrePromptShown);
    verifyNever(push.status);
  });

  test('already shown: never, and the phone is not asked', () async {
    shown = true;

    expect(await run(signedIn: true), isFalse);
    verifyNever(push.status);
  });

  test('permission already granted (or an Android that needs none): not '
      'due', () async {
    status = NotificationPermission.granted;

    expect(await run(signedIn: true), isFalse);
  });

  test('params compare by value', () {
    expect(
      const ShouldShowPrePromptParams(signedIn: true),
      const ShouldShowPrePromptParams(signedIn: true),
    );
    expect(
      const ShouldShowPrePromptParams(signedIn: true) ==
          const ShouldShowPrePromptParams(signedIn: false),
      isFalse,
    );
  });
}
