// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_applications_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MyApplicationsModel _$MyApplicationsModelFromJson(Map<String, dynamic> json) =>
    _MyApplicationsModel(
      fullName: json['fullName'] as String?,
      phone: json['phone'] as String?,
      countryCode: json['countryCode'] as String?,
      applications:
          (json['applications'] as List<dynamic>?)
              ?.map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ApplicationModel>[],
    );
