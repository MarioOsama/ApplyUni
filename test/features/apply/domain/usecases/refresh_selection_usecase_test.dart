import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_samples.dart';

void main() {
  late SelectionRepositoryImpl selection;
  late RefreshSelectionUseCase useCase;

  setUp(() {
    selection = SelectionRepositoryImpl(SelectionStore());
    useCase = RefreshSelectionUseCase(selection);
  });

  test('started from a record with no fee, the selection ends up with the '
      'one with a fee (FR-003a)', () {
    // "Foundation in Design" three times at university 5; the student
    // opened the one with no fee.
    final noFee = ApplySamples.programme(
      id: 1,
      universityId: 5,
      name: 'Foundation in Design',
      fee: null,
    );
    final withFee = ApplySamples.programme(
      id: 2,
      universityId: 5,
      name: 'Foundation in Design',
      fee: '3000',
    );
    selection.start(
      Selection(
        subject: noFee,
        startUniversityId: 5,
        universities: [ApplySamples.offering(5, programme: noFee, name: 'U5')],
      ),
    );
    useCase([
      ApplySamples.offering(5, programme: withFee, name: 'Listed U5'),
    ]);
    final current = selection.current!;
    expect(current.universities.single.programme.id, 2);
    expect(current.universities.single.universityName, 'Listed U5');
    // The subject stays the record the student opened.
    expect(current.subject, noFee);
  });

  test('universities not found keep what they had; order is kept', () {
    selection.start(ApplySamples.selection([1, 2, 3]));
    final fresh = ApplySamples.offering(3, name: 'Fresh 3');
    useCase([fresh]);
    final ids = [
      for (final o in selection.current!.universities) o.universityId,
    ];
    expect(ids, [1, 2, 3]);
    expect(selection.current!.universities[2], fresh);
    expect(selection.current!.universities[1], ApplySamples.offering(2));
  });

  test('offerings of another programme are ignored; no selection: nothing', () {
    useCase([ApplySamples.offering(1)]);
    expect(selection.current, isNull);
    selection.start(ApplySamples.selection());
    final before = selection.current;
    useCase([
      ApplySamples.offering(
        1,
        programme: ApplySamples.programme(name: 'Other'),
      ),
    ]);
    expect(selection.current, before);
  });

  test('a record that moved to another department is not taken: the '
      'university keeps the record it had (research R16)', () {
    selection.start(ApplySamples.selection([1, 2]));
    final before = selection.current;
    useCase([
      ApplySamples.offering(
        2,
        programme: ApplySamples.programme(
          id: 999,
          universityId: 2,
          universityName: 'University 2',
          departmentId: 30,
        ),
      ),
    ]);
    expect(selection.current, before);
    expect(selection.current!.universities[1].programme.id, 102);
  });
}
