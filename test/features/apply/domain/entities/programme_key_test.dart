import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_samples.dart';

void main() {
  test('case, trailing and inner spaces are ignored (FR-002)', () {
    expect(
      ProgrammeKey('Diploma in accounting ', 6),
      ProgrammeKey('Diploma  in Accounting', 6),
    );
    expect(
      ProgrammeKey('\tDiploma In\nAccounting', 6),
      ProgrammeKey('diploma in accounting', 6),
    );
    expect(ProgrammeKey(' Diploma  in  X ', 6).normalisedName, 'diploma in x');
  });

  test('a different level or name is a different programme', () {
    expect(
      ProgrammeKey('Diploma in Accounting', 6),
      isNot(ProgrammeKey('Diploma in Accounting', 5)),
    );
    expect(
      ProgrammeKey('Diploma in Accounting', 6),
      isNot(ProgrammeKey('Diploma in Accounting (ODL)', 6)),
    );
    expect(
      ProgrammeKey('Diploma in Accounting', 6),
      isNot(ProgrammeKey('Diploma in Accountancy', 6)),
    );
  });

  test('of(programme) reads its name and level', () {
    expect(
      ProgrammeKey.of(ApplySamples.programme(name: 'Diploma In Accounting')),
      ProgrammeKey('diploma in accounting', 6),
    );
  });
}
