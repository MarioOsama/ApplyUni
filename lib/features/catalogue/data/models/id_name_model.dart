import 'package:freezed_annotation/freezed_annotation.dart';

part 'id_name_model.freezed.dart';
part 'id_name_model.g.dart';

/// An `{id, name}` pair: a programme's `university`, `degree` and
/// `department` (captured 2026-11-07, `test/fixtures/api/catalogue/`).
@Freezed(toJson: false)
abstract class IdNameModel with _$IdNameModel {
  /// Creates an [IdNameModel].
  const factory IdNameModel({required int id, required String name}) =
      _IdNameModel;

  /// Parses an `{id, name}` object.
  factory IdNameModel.fromJson(Map<String, dynamic> json) =>
      _$IdNameModelFromJson(json);
}
