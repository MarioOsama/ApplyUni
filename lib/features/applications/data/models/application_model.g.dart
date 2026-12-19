// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApplicationModel _$ApplicationModelFromJson(Map<String, dynamic> json) =>
    _ApplicationModel(
      applicationId: (json['applicationId'] as num).toInt(),
      department: ApplicationDepartmentModel.fromJson(
        json['department'] as Map<String, dynamic>,
      ),
      sheetId: json['sheetId'] as String?,
      createdDate: json['createdDate'] as String?,
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) => ApplicationItemModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <ApplicationItemModel>[],
    );
