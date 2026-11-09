import 'package:apply_uni_app/features/catalogue/domain/services/field_grouping.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../catalogue_fixtures.dart';

List<({int id, String name})> _departments() {
  final body = catalogueFixtureBody('departments_list_200')! as Map;
  return [
    for (final item in body['data'] as List)
      (id: (item as Map)['id'] as int, name: item['name'] as String),
  ];
}

void main() {
  final fields = FieldGrouping.group(_departments());

  test('the real departments make 40 fields', () {
    expect(fields, hasLength(40));
  });

  test('all-capitals names become sentence case; typos are kept', () {
    final names = fields.map((f) => f.displayName).toList();
    expect(names, contains('Accounting, banking, finance'));
    expect(names, contains('Law'));
    expect(names, contains('Buissness Administration'));
    expect(names, isNot(contains('ACCOUNTING, BANKING, FINANCE')));
  });

  test('engineering has 6 ids and its id is the smallest', () {
    final engineering = fields.singleWhere((f) => f.key == 'engineering');
    expect(engineering.departmentIds, hasLength(6));
    expect(engineering.id, 8);
  });

  test('fields keep the order each name first appears in', () {
    expect(fields.first.key, 'accounting, banking, finance');
  });

  test('stray spaces and case merge into one field', () {
    final merged = FieldGrouping.group(const [
      (id: 5, name: '  Data   Science '),
      (id: 3, name: 'data science'),
      (id: 9, name: 'DATA SCIENCE'),
    ]);
    expect(merged, hasLength(1));
    expect(merged.single.id, 3);
    expect(merged.single.departmentIds, [5, 3, 9]);
    expect(merged.single.displayName, 'Data Science');
  });

  test('a blank name is skipped', () {
    expect(FieldGrouping.group(const [(id: 1, name: '  ')]), isEmpty);
  });

  test('any member id resolves to its field', () {
    final engineering = fields.singleWhere((f) => f.key == 'engineering');
    for (final id in engineering.departmentIds) {
      expect(FieldGrouping.byAnyDepartmentId(fields, id), engineering);
    }
    expect(FieldGrouping.byAnyDepartmentId(fields, 999999), isNull);
  });

  test('one department name reads as its field would', () {
    expect(
      FieldGrouping.displayName('  ACCOUNTING,   BANKING, FINANCE '),
      'Accounting, banking, finance',
    );
    expect(FieldGrouping.displayName('Computer Science'), 'Computer Science');
  });
}
