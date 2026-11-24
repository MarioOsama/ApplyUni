// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'past_application_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PastApplicationModel _$PastApplicationModelFromJson(
  Map<String, dynamic> json,
) => _PastApplicationModel(
  applicationId: (json['applicationId'] as num).toInt(),
  items:
      (json['items'] as List<dynamic>?)
          ?.map(
            (e) => PastApplicationItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <PastApplicationItemModel>[],
);

_PastApplicationItemModel _$PastApplicationItemModelFromJson(
  Map<String, dynamic> json,
) => _PastApplicationItemModel(
  programId: (json['programId'] as num?)?.toInt(),
  programName: json['programName'] as String?,
  universityId: (json['universityId'] as num?)?.toInt(),
);
