import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../apply_mocks.dart';

void main() {
  test('removes the university through the repository', () {
    final repository = MockSelectionRepository();
    RemoveUniversityUseCase(repository)(4);
    verify(() => repository.remove(4)).called(1);
  });
}
