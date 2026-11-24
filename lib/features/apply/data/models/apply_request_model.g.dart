// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'apply_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$ApplyRequestModelToJson(ApplyRequestModel instance) =>
    <String, dynamic>{
      'fullName': instance.fullName,
      'phone': instance.phone,
      'countryCode': instance.countryCode,
      'departmentId': instance.departmentId,
      'items': instance.items.map((e) => e.toJson()).toList(),
    };

Map<String, dynamic> _$ApplyRequestItemModelToJson(
  ApplyRequestItemModel instance,
) => <String, dynamic>{
  'programId': instance.programId,
  'universityId': instance.universityId,
};
