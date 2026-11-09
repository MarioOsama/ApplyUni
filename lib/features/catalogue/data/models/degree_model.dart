import 'package:apply_uni_app/features/catalogue/data/models/model_values.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'degree_model.freezed.dart';
part 'degree_model.g.dart';

/// One item of `GET degrees` (captured 2026-11-07, `degrees_list_200.json`).
@Freezed(toJson: false)
abstract class DegreeModel with _$DegreeModel {
  /// Creates a [DegreeModel].
  const factory DegreeModel({
    required int id,
    required String name,
    String? nameAr,
  }) = _DegreeModel;

  const DegreeModel._();

  /// Parses one degree object.
  factory DegreeModel.fromJson(Map<String, dynamic> json) =>
      _$DegreeModelFromJson(json);

  /// The level, with trimmed names; a blank Arabic name is null.
  Level toEntity() =>
      Level(id: id, nameEn: name.trim(), nameAr: trimmedOrNull(nameAr));
}
