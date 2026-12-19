import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/toggle_university_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_samples.dart';

void main() {
  late SelectionRepositoryImpl selection;
  late ToggleUniversityUseCase useCase;

  setUp(() {
    selection = SelectionRepositoryImpl(SelectionStore());
    useCase = ToggleUniversityUseCase(selection);
  });

  ToggleUniversityParams tick(int universityId) => ToggleUniversityParams(
    subject: ApplySamples.programme(),
    startUniversityId: 1,
    offering: ApplySamples.offering(universityId),
  );

  test('ticks and unticks through the selection', () {
    selection.start(ApplySamples.selection());
    expect(useCase(tick(2)), ToggleOutcome.added);
    expect(useCase(tick(2)), ToggleOutcome.removed);
    expect(selection.current!.count, 1);
  });

  test('unticking the last clears; a new tick starts again with the same '
      'programme and start (US1 #6)', () {
    selection.start(ApplySamples.selection());
    expect(useCase(tick(1)), ToggleOutcome.cleared);
    expect(selection.current, isNull);
    expect(useCase(tick(3)), ToggleOutcome.added);
    final current = selection.current!;
    expect(current.subject, ApplySamples.programme());
    expect(current.startUniversityId, 1);
    expect(current.universities.single.universityId, 3);
  });

  test('at 5 a sixth is refused (FR-004)', () {
    selection.start(ApplySamples.selection([1, 2, 3, 4, 5]));
    expect(useCase(tick(6)), ToggleOutcome.limitReached);
  });

  test('the selection moved to another programme: nothing changes', () {
    final before = ApplySamples.selection();
    selection.start(before);
    final params = ToggleUniversityParams(
      subject: ApplySamples.programme(name: 'Diploma in Accountancy'),
      startUniversityId: 1,
      offering: ApplySamples.offering(
        2,
        programme: ApplySamples.programme(
          universityId: 2,
          name: 'Diploma in Accountancy',
        ),
      ),
    );
    expect(useCase(params), ToggleOutcome.ignored);
    expect(selection.current, before);
  });
}
