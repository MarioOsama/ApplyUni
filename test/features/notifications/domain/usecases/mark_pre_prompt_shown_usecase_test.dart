import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_pre_prompt_shown_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockPush extends Mock implements PushRepository {}

void main() {
  test('records the flag and succeeds', () async {
    final push = _MockPush();
    when(push.markPrePromptShown).thenAnswer((_) async {});

    expect(
      await MarkPrePromptShownUseCase(push)(const NoParams()),
      const Right<Object, Unit>(unit),
    );
    verify(push.markPrePromptShown).called(1);
  });
}
