// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'uploaded_document_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UploadedDocumentModel {

 String get type; String? get fileName; String? get driveId; String? get createdDate;
/// Create a copy of UploadedDocumentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadedDocumentModelCopyWith<UploadedDocumentModel> get copyWith => _$UploadedDocumentModelCopyWithImpl<UploadedDocumentModel>(this as UploadedDocumentModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadedDocumentModel&&(identical(other.type, type) || other.type == type)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.driveId, driveId) || other.driveId == driveId)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,fileName,driveId,createdDate);



}

/// @nodoc
abstract mixin class $UploadedDocumentModelCopyWith<$Res>  {
  factory $UploadedDocumentModelCopyWith(UploadedDocumentModel value, $Res Function(UploadedDocumentModel) _then) = _$UploadedDocumentModelCopyWithImpl;
@useResult
$Res call({
 String type, String? fileName, String? driveId, String? createdDate
});




}
/// @nodoc
class _$UploadedDocumentModelCopyWithImpl<$Res>
    implements $UploadedDocumentModelCopyWith<$Res> {
  _$UploadedDocumentModelCopyWithImpl(this._self, this._then);

  final UploadedDocumentModel _self;
  final $Res Function(UploadedDocumentModel) _then;

/// Create a copy of UploadedDocumentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? fileName = freezed,Object? driveId = freezed,Object? createdDate = freezed,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,driveId: freezed == driveId ? _self.driveId : driveId // ignore: cast_nullable_to_non_nullable
as String?,createdDate: freezed == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadedDocumentModel].
extension UploadedDocumentModelPatterns on UploadedDocumentModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadedDocumentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadedDocumentModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadedDocumentModel value)  $default,){
final _that = this;
switch (_that) {
case _UploadedDocumentModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadedDocumentModel value)?  $default,){
final _that = this;
switch (_that) {
case _UploadedDocumentModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  String? fileName,  String? driveId,  String? createdDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadedDocumentModel() when $default != null:
return $default(_that.type,_that.fileName,_that.driveId,_that.createdDate);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  String? fileName,  String? driveId,  String? createdDate)  $default,) {final _that = this;
switch (_that) {
case _UploadedDocumentModel():
return $default(_that.type,_that.fileName,_that.driveId,_that.createdDate);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  String? fileName,  String? driveId,  String? createdDate)?  $default,) {final _that = this;
switch (_that) {
case _UploadedDocumentModel() when $default != null:
return $default(_that.type,_that.fileName,_that.driveId,_that.createdDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _UploadedDocumentModel extends UploadedDocumentModel {
  const _UploadedDocumentModel({required this.type, this.fileName, this.driveId, this.createdDate}): super._();
  factory _UploadedDocumentModel.fromJson(Map<String, dynamic> json) => _$UploadedDocumentModelFromJson(json);

@override final  String type;
@override final  String? fileName;
@override final  String? driveId;
@override final  String? createdDate;

/// Create a copy of UploadedDocumentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadedDocumentModelCopyWith<_UploadedDocumentModel> get copyWith => __$UploadedDocumentModelCopyWithImpl<_UploadedDocumentModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadedDocumentModel&&(identical(other.type, type) || other.type == type)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.driveId, driveId) || other.driveId == driveId)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,fileName,driveId,createdDate);



}

/// @nodoc
abstract mixin class _$UploadedDocumentModelCopyWith<$Res> implements $UploadedDocumentModelCopyWith<$Res> {
  factory _$UploadedDocumentModelCopyWith(_UploadedDocumentModel value, $Res Function(_UploadedDocumentModel) _then) = __$UploadedDocumentModelCopyWithImpl;
@override @useResult
$Res call({
 String type, String? fileName, String? driveId, String? createdDate
});




}
/// @nodoc
class __$UploadedDocumentModelCopyWithImpl<$Res>
    implements _$UploadedDocumentModelCopyWith<$Res> {
  __$UploadedDocumentModelCopyWithImpl(this._self, this._then);

  final _UploadedDocumentModel _self;
  final $Res Function(_UploadedDocumentModel) _then;

/// Create a copy of UploadedDocumentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? fileName = freezed,Object? driveId = freezed,Object? createdDate = freezed,}) {
  return _then(_UploadedDocumentModel(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,driveId: freezed == driveId ? _self.driveId : driveId // ignore: cast_nullable_to_non_nullable
as String?,createdDate: freezed == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
