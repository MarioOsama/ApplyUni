// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uploaded_document_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UploadedDocumentModel _$UploadedDocumentModelFromJson(
  Map<String, dynamic> json,
) => _UploadedDocumentModel(
  type: json['type'] as String,
  files:
      (json['files'] as List<dynamic>?)
          ?.map((e) => DocumentFileModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DocumentFileModel>[],
);
