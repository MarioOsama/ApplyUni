// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'university_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UniversityModel _$UniversityModelFromJson(Map<String, dynamic> json) =>
    _UniversityModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      slug: json['slug'] as String?,
      category: json['category'] as String?,
      country: json['country'] as String?,
      location: json['location'] as String?,
      programsCount: (json['programsCount'] as num?)?.toInt(),
      studentsCount: (json['studentsCount'] as num?)?.toInt(),
      annualFeeFromUsd: json['annualFeeFromUsd'] as num?,
      logoUrl: json['logoUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
