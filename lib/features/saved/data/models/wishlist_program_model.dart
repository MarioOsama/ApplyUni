import 'package:freezed_annotation/freezed_annotation.dart';

part 'wishlist_program_model.freezed.dart';
part 'wishlist_program_model.g.dart';

/// The `program` summary inside a wishlist item (captured 2026-11-10,
/// `wishlist_list_three_200.json`; data-model §3.1).
///
/// Only what the Saved list shows is kept; `imageUrl`, `duration`,
/// `intake` and `feePerYearUsd` are in the reply and left out.
@Freezed(toJson: false)
abstract class WishlistProgramModel with _$WishlistProgramModel {
  /// Creates a [WishlistProgramModel].
  const factory WishlistProgramModel({
    required int id,
    required String name,
    required int universityId,
    required String universityName,
    String? universityLogoUrl,
    String? feePerYear,
    int? degreeId,
    String? degreeName,
    int? departmentId,
    String? departmentName,
  }) = _WishlistProgramModel;

  /// Parses one `program` object.
  factory WishlistProgramModel.fromJson(Map<String, dynamic> json) =>
      _$WishlistProgramModelFromJson(json);
}
