import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/level_ordering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../catalogue_fixtures.dart';

List<Level> _degrees() {
  final body = catalogueFixtureBody('degrees_list_200')! as Map;
  return [
    for (final item in body['data'] as List)
      Level(
        id: (item as Map)['id'] as int,
        nameEn: item['name'] as String,
        nameAr: item['nameAr'] as String?,
      ),
  ];
}

void main() {
  final degrees = _degrees();
  // Every level has programmes except International Schools (id 4).
  final totals = {
    for (final level in degrees) level.id: level.id == 4 ? 0 : 10,
  };

  test('visible levels are in study order, and a total of 0 is hidden', () {
    expect(
      LevelOrdering.visible(degrees, totals).map((l) => l.nameEn).toList(),
      [
        'Certificate',
        'Foundation',
        'Diploma',
        'Bachelor',
        'Masters',
        'Phd',
        'Doctor',
      ],
    );
  });

  test('a level missing from the totals is hidden', () {
    expect(LevelOrdering.visible(degrees, const {}), isEmpty);
  });

  test('an unknown name comes after the known ones, in catalogue order', () {
    final levels = [
      const Level(id: 30, nameEn: 'Pre-U'),
      ...degrees,
      const Level(id: 31, nameEn: 'Executive'),
    ];
    expect(LevelOrdering.ordered(levels).map((l) => l.nameEn).toList(), [
      'Certificate',
      'Foundation',
      'Diploma',
      'Bachelor',
      'Masters',
      'Phd',
      'Doctor',
      // Unknown names, in their catalogue order.
      'Pre-U',
      'International Schools',
      'Executive',
    ]);
  });

  test('case is ignored', () {
    final names = LevelOrdering.ordered(const [
      Level(id: 1, nameEn: 'DIPLOMA'),
      Level(id: 2, nameEn: 'certificate'),
    ]).map((l) => l.nameEn);
    expect(names, ['certificate', 'DIPLOMA']);
  });
}
