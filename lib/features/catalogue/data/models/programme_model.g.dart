// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'programme_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProgrammeModel _$ProgrammeModelFromJson(
  Map<String, dynamic> json,
) => _ProgrammeModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  university: IdNameModel.fromJson(json['university'] as Map<String, dynamic>),
  degree: IdNameModel.fromJson(json['degree'] as Map<String, dynamic>),
  department: IdNameModel.fromJson(json['department'] as Map<String, dynamic>),
  imageUrl: json['imageUrl'] as String?,
  description: json['description'] as String?,
  duration: json['duration'] as String?,
  studyMode: json['studyMode'] as String?,
  intake: json['intake'] as String?,
  feePerYear: json['feePerYear'] as String?,
  feePerYearUsd: json['feePerYearUsd'] as num?,
  scholarshipPercentage: json['scholarshipPercentage'],
  scholarshipFeePerYear: json['scholarshipFeePerYear'] as String?,
);
