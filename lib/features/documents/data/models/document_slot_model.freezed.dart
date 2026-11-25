// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document_slot_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DocumentSlotModel {

 String get type; bool get uploaded; String? get fileName; String? get driveId; String? get createdDate;
/// Create a copy of DocumentSlotModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentSlotModelCopyWith<DocumentSlotModel> get copyWith => _$DocumentSlotModelCopyWithImpl<DocumentSlotModel>(this as DocumentSlotModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentSlotModel&&(identical(other.type, type) || other.type == type)&&(identical(other.uploaded, uploaded) || other.uploaded == uploaded)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.driveId, driveId) || other.driveId == driveId)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,uploaded,fileName,driveId,createdDate);



}

/// @nodoc
abstract mixin class $DocumentSlotModelCopyWith<$Res>  {
  factory $DocumentSlotModelCopyWith(DocumentSlotModel value, $Res Function(DocumentSlotModel) _then) = _$DocumentSlotModelCopyWithImpl;
@useResult
$Res call({
 String type, bool uploaded, String? fileName, String? driveId, String? createdDate
});




}
/// @nodoc
class _$DocumentSlotModelCopyWithImpl<$Res>
    implements $DocumentSlotModelCopyWith<$Res> {
  _$DocumentSlotModelCopyWithImpl(this._self, this._then);

  final DocumentSlotModel _self;
  final $Res Function(DocumentSlotModel) _then;

/// Create a copy of DocumentSlotModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? uploaded = null,Object? fileName = freezed,Object? driveId = freezed,Object? createdDate = freezed,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,uploaded: null == uploaded ? _self.uploaded : uploaded // ignore: cast_nullable_to_non_nullable
as bool,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,driveId: freezed == driveId ? _self.driveId : driveId // ignore: cast_nullable_to_non_nullable
as String?,createdDate: freezed == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentSlotModel].
extension DocumentSlotModelPatterns on DocumentSlotModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentSlotModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentSlotModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentSlotModel value)  $default,){
final _that = this;
switch (_that) {
case _DocumentSlotModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentSlotModel value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentSlotModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  bool uploaded,  String? fileName,  String? driveId,  String? createdDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentSlotModel() when $default != null:
return $default(_that.type,_that.uploaded,_that.fileName,_that.driveId,_that.createdDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  bool uploaded,  String? fileName,  String? driveId,  String? createdDate)  $default,) {final _that = this;
switch (_that) {
case _DocumentSlotModel():
return $default(_that.type,_that.uploaded,_that.fileName,_that.driveId,_that.createdDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  bool uploaded,  String? fileName,  String? driveId,  String? createdDate)?  $default,) {final _that = this;
switch (_that) {
case _DocumentSlotModel() when $default != null:
return $default(_that.type,_that.uploaded,_that.fileName,_that.driveId,_that.createdDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DocumentSlotModel extends DocumentSlotModel {
  const _DocumentSlotModel({required this.type, this.uploaded = false, this.fileName, this.driveId, this.createdDate}): super._();
  factory _DocumentSlotModel.fromJson(Map<String, dynamic> json) => _$DocumentSlotModelFromJson(json);

@override final  String type;
@override@JsonKey() final  bool uploaded;
@override final  String? fileName;
@override final  String? driveId;
@override final  String? createdDate;

/// Create a copy of DocumentSlotModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentSlotModelCopyWith<_DocumentSlotModel> get copyWith => __$DocumentSlotModelCopyWithImpl<_DocumentSlotModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentSlotModel&&(identical(other.type, type) || other.type == type)&&(identical(other.uploaded, uploaded) || other.uploaded == uploaded)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.driveId, driveId) || other.driveId == driveId)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,uploaded,fileName,driveId,createdDate);



}

/// @nodoc
abstract mixin class _$DocumentSlotModelCopyWith<$Res> implements $DocumentSlotModelCopyWith<$Res> {
  factory _$DocumentSlotModelCopyWith(_DocumentSlotModel value, $Res Function(_DocumentSlotModel) _then) = __$DocumentSlotModelCopyWithImpl;
@override @useResult
$Res call({
 String type, bool uploaded, String? fileName, String? driveId, String? createdDate
});




}
/// @nodoc
class __$DocumentSlotModelCopyWithImpl<$Res>
    implements _$DocumentSlotModelCopyWith<$Res> {
  __$DocumentSlotModelCopyWithImpl(this._self, this._then);

  final _DocumentSlotModel _self;
  final $Res Function(_DocumentSlotModel) _then;

/// Create a copy of DocumentSlotModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? uploaded = null,Object? fileName = freezed,Object? driveId = freezed,Object? createdDate = freezed,}) {
  return _then(_DocumentSlotModel(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,uploaded: null == uploaded ? _self.uploaded : uploaded // ignore: cast_nullable_to_non_nullable
as bool,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,driveId: freezed == driveId ? _self.driveId : driveId // ignore: cast_nullable_to_non_nullable
as String?,createdDate: freezed == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
