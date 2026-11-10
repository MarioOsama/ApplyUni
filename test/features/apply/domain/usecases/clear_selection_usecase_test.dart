import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../apply_mocks.dart';

void main() {
  test('clears through the repository', () {
    final repository = MockSelectionRepository();
    ClearSelectionUseCase(repository)();
    verify(repository.clear).called(1);
  });
}
