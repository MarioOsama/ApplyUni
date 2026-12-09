// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoginResponseModel _$LoginResponseModelFromJson(Map<String, dynamic> json) =>
    _LoginResponseModel(
      token: json['token'] as String,
      user: LoginUserModel.fromJson(json['user'] as Map<String, dynamic>),
      expiration: json['expiration'] == null
          ? null
          : DateTime.parse(json['expiration'] as String),
      hasPassword: json['hasPassword'] as bool? ?? true,
    );
