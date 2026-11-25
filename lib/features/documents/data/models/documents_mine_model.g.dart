// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'documents_mine_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DocumentsMineModel _$DocumentsMineModelFromJson(Map<String, dynamic> json) =>
    _DocumentsMineModel(
      complete: json['complete'] as bool? ?? false,
      documents:
          (json['documents'] as List<dynamic>?)
              ?.map(
                (e) => DocumentSlotModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <DocumentSlotModel>[],
    );
