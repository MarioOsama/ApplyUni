// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApplicationItemModel _$ApplicationItemModelFromJson(
  Map<String, dynamic> json,
) => _ApplicationItemModel(
  programId: (json['programId'] as num).toInt(),
  universityId: (json['universityId'] as num).toInt(),
  programName: json['programName'] as String?,
  universityName: json['universityName'] as String?,
  universityLogoUrl: json['universityLogoUrl'] as String?,
);
