import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_samples.dart';

const _diploma = Level(id: 6, nameEn: 'Diploma', nameAr: 'دبلومه');
const _accounting = Field(
  id: 1,
  key: 'accounting',
  displayName: 'Accounting, banking & finance',
  departmentIds: [1, 7],
);

void main() {
  final programme = ApplySamples.programme();

  test("levelOf finds the programme's level by id, or null", () {
    expect(
      const ProgrammeLabels(levels: [_diploma]).levelOf(programme),
      _diploma,
    );
    expect(ProgrammeLabels.none.levelOf(programme), isNull);
    expect(
      const ProgrammeLabels(
        levels: [Level(id: 9, nameEn: 'Bachelor')],
      ).levelOf(programme),
      isNull,
    );
  });

  test("fieldOf names the department's field, else the department as a "
      'field reads it', () {
    expect(
      const ProgrammeLabels(fields: [_accounting]).fieldOf(programme),
      'Accounting, banking & finance',
    );
    // ACCOUNTING, BANKING, FINANCE in sentence case.
    expect(
      ProgrammeLabels.none.fieldOf(programme),
      'Accounting, banking, finance',
    );
  });
}
