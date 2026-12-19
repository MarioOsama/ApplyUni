// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wishlist_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WishlistItemModel _$WishlistItemModelFromJson(Map<String, dynamic> json) =>
    _WishlistItemModel(
      id: (json['id'] as num).toInt(),
      programId: (json['programId'] as num).toInt(),
      createdDate: json['createdDate'] as String,
      program: json['program'] == null
          ? null
          : WishlistProgramModel.fromJson(
              json['program'] as Map<String, dynamic>,
            ),
    );
