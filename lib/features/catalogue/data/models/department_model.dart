import 'package:freezed_annotation/freezed_annotation.dart';

part 'department_model.freezed.dart';
part 'department_model.g.dart';

/// One item of `GET departments` (captured 2026-11-07,
/// `departments_list_200.json`). The catalogue lists one per university
/// and department, so names repeat; `FieldGrouping` merges them.
@Freezed(toJson: false)
abstract class DepartmentModel with _$DepartmentModel {
  /// Creates a [DepartmentModel].
  const factory DepartmentModel({required int id, required String name}) =
      _DepartmentModel;

  const DepartmentModel._();

  /// Parses one department object.
  factory DepartmentModel.fromJson(Map<String, dynamic> json) =>
      _$DepartmentModelFromJson(json);

  /// The `(id, name)` that `FieldGrouping` takes. A department is a
  /// data-layer value only (data-model §1): the domain sees fields.
  ({int id, String name}) toEntity() => (id: id, name: name);
}
