// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wishlist_program_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WishlistProgramModel _$WishlistProgramModelFromJson(
  Map<String, dynamic> json,
) => _WishlistProgramModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  universityId: (json['universityId'] as num).toInt(),
  universityName: json['universityName'] as String,
  universityLogoUrl: json['universityLogoUrl'] as String?,
  feePerYear: json['feePerYear'] as String?,
  degreeId: (json['degreeId'] as num?)?.toInt(),
  degreeName: json['degreeName'] as String?,
  departmentId: (json['departmentId'] as num?)?.toInt(),
  departmentName: json['departmentName'] as String?,
);
