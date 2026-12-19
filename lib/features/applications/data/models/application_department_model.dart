import 'package:freezed_annotation/freezed_annotation.dart';

part 'application_department_model.freezed.dart';
part 'application_department_model.g.dart';

/// The `department: {id, name}` of an application in `GET Application/mine`.
///
/// Only the id is used. The name is the server's capitalised one
/// ("ACCOUNTING, BANKING, FINANCE"), never shown: the card uses the
/// catalogue's field name (spec 007, research R4).
@Freezed(toJson: false)
abstract class ApplicationDepartmentModel with _$ApplicationDepartmentModel {
  /// Creates an [ApplicationDepartmentModel].
  const factory ApplicationDepartmentModel({
    required int id,
    String? name,
  }) = _ApplicationDepartmentModel;

  const ApplicationDepartmentModel._();

  /// Parses the department.
  factory ApplicationDepartmentModel.fromJson(Map<String, dynamic> json) =>
      _$ApplicationDepartmentModelFromJson(json);

  @override
  String toString() => 'ApplicationDepartmentModel(id: $id)';
}
