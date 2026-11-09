import 'package:apply_uni_app/features/catalogue/data/models/department_model.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/field_grouping.dart';

import 'catalogue_fixtures.dart';

/// The 40 fields of the captured `/departments`, grouped as the app groups
/// them (research R5).
List<Field> capturedFields() {
  final body =
      catalogueFixtureBody('departments_list_200')! as Map<String, Object?>;
  final data = body['data']! as List<Object?>;
  return FieldGrouping.group([
    for (final json in data)
      DepartmentModel.fromJson(json! as Map<String, dynamic>).toEntity(),
  ]);
}
