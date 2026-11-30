// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_slot_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DocumentSlotModel _$DocumentSlotModelFromJson(Map<String, dynamic> json) =>
    _DocumentSlotModel(
      type: json['type'] as String,
      uploaded: json['uploaded'] as bool? ?? false,
      files:
          (json['files'] as List<dynamic>?)
              ?.map(
                (e) => DocumentFileModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <DocumentFileModel>[],
    );
