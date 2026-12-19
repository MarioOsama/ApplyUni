// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document_file_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DocumentFileModel {

 int get id; String? get fileName; String? get driveId; String? get createdDate;
/// Create a copy of DocumentFileModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentFileModelCopyWith<DocumentFileModel> get copyWith => _$DocumentFileModelCopyWithImpl<DocumentFileModel>(this as DocumentFileModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentFileModel&&(identical(other.id, id) || other.id == id)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.driveId, driveId) || other.driveId == driveId)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fileName,driveId,createdDate);



}

/// @nodoc
abstract mixin class $DocumentFileModelCopyWith<$Res>  {
  factory $DocumentFileModelCopyWith(DocumentFileModel value, $Res Function(DocumentFileModel) _then) = _$DocumentFileModelCopyWithImpl;
@useResult
$Res call({
 int id, String? fileName, String? driveId, String? createdDate
});




}
/// @nodoc
class _$DocumentFileModelCopyWithImpl<$Res>
    implements $DocumentFileModelCopyWith<$Res> {
  _$DocumentFileModelCopyWithImpl(this._self, this._then);

  final DocumentFileModel _self;
  final $Res Function(DocumentFileModel) _then;

/// Create a copy of DocumentFileModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fileName = freezed,Object? driveId = freezed,Object? createdDate = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,driveId: freezed == driveId ? _self.driveId : driveId // ignore: cast_nullable_to_non_nullable
as String?,createdDate: freezed == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentFileModel].
extension DocumentFileModelPatterns on DocumentFileModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentFileModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentFileModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentFileModel value)  $default,){
final _that = this;
switch (_that) {
case _DocumentFileModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentFileModel value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentFileModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String? fileName,  String? driveId,  String? createdDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentFileModel() when $default != null:
return $default(_that.id,_that.fileName,_that.driveId,_that.createdDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String? fileName,  String? driveId,  String? createdDate)  $default,) {final _that = this;
switch (_that) {
case _DocumentFileModel():
return $default(_that.id,_that.fileName,_that.driveId,_that.createdDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String? fileName,  String? driveId,  String? createdDate)?  $default,) {final _that = this;
switch (_that) {
case _DocumentFileModel() when $default != null:
return $default(_that.id,_that.fileName,_that.driveId,_that.createdDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DocumentFileModel extends DocumentFileModel {
  const _DocumentFileModel({required this.id, this.fileName, this.driveId, this.createdDate}): super._();
  factory _DocumentFileModel.fromJson(Map<String, dynamic> json) => _$DocumentFileModelFromJson(json);

@override final  int id;
@override final  String? fileName;
@override final  String? driveId;
@override final  String? createdDate;

/// Create a copy of DocumentFileModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentFileModelCopyWith<_DocumentFileModel> get copyWith => __$DocumentFileModelCopyWithImpl<_DocumentFileModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentFileModel&&(identical(other.id, id) || other.id == id)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.driveId, driveId) || other.driveId == driveId)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fileName,driveId,createdDate);



}

/// @nodoc
abstract mixin class _$DocumentFileModelCopyWith<$Res> implements $DocumentFileModelCopyWith<$Res> {
  factory _$DocumentFileModelCopyWith(_DocumentFileModel value, $Res Function(_DocumentFileModel) _then) = __$DocumentFileModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String? fileName, String? driveId, String? createdDate
});




}
/// @nodoc
class __$DocumentFileModelCopyWithImpl<$Res>
    implements _$DocumentFileModelCopyWith<$Res> {
  __$DocumentFileModelCopyWithImpl(this._self, this._then);

  final _DocumentFileModel _self;
  final $Res Function(_DocumentFileModel) _then;

/// Create a copy of DocumentFileModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fileName = freezed,Object? driveId = freezed,Object? createdDate = freezed,}) {
  return _then(_DocumentFileModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,driveId: freezed == driveId ? _self.driveId : driveId // ignore: cast_nullable_to_non_nullable
as String?,createdDate: freezed == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
