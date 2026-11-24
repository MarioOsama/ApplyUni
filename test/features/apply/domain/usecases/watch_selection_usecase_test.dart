import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../apply_mocks.dart';
import '../../apply_samples.dart';

void main() {
  test("streams the repository's selection and reads the current one", () {
    final repository = MockSelectionRepository();
    final selection = ApplySamples.selection();
    when(repository.watch).thenAnswer(
      (_) => Stream<Selection?>.fromIterable([selection, null]),
    );
    when(() => repository.current).thenReturn(selection);
    final useCase = WatchSelectionUseCase(repository);
    expect(useCase(const NoParams()), emitsInOrder([selection, null]));
    expect(useCase.current, selection);
  });
}
