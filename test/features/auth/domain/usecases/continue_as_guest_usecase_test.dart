import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('turns guest mode on and returns Right(unit)', () async {
    final preferences = MockAuthPreferencesRepository();
    when(preferences.continueAsGuest).thenAnswer((_) async {});

    expect(
      await ContinueAsGuestUseCase(preferences)(const NoParams()),
      const Right<Failure, Unit>(unit),
    );
    verify(preferences.continueAsGuest).called(1);
  });
}
