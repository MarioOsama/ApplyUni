// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'programme_page_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProgrammePageModel _$ProgrammePageModelFromJson(Map<String, dynamic> json) =>
    _ProgrammePageModel(
      items: (json['items'] as List<dynamic>)
          .map((e) => ProgrammeModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      perPage: (json['perPage'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      lastPage: (json['lastPage'] as num).toInt(),
    );
