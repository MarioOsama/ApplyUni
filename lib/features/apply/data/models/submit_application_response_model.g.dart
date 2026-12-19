// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_application_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SubmitApplicationResponseModel _$SubmitApplicationResponseModelFromJson(
  Map<String, dynamic> json,
) => _SubmitApplicationResponseModel(
  applicationId: (json['applicationId'] as num).toInt(),
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => SubmittedItemModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SubmittedItemModel>[],
);

_SubmittedItemModel _$SubmittedItemModelFromJson(Map<String, dynamic> json) =>
    _SubmittedItemModel(
      universityId: (json['universityId'] as num).toInt(),
      programId: (json['programId'] as num?)?.toInt(),
      programName: json['programName'] as String?,
      universityName: json['universityName'] as String?,
    );
