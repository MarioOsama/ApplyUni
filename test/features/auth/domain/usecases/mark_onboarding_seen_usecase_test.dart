import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/mark_onboarding_seen_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('records onboarding as seen and returns Right(unit)', () async {
    final preferences = MockAuthPreferencesRepository();
    when(preferences.markOnboardingSeen).thenAnswer((_) async {});

    expect(
      await MarkOnboardingSeenUseCase(preferences)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
    verify(preferences.markOnboardingSeen).called(1);
  });
}
