// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wishlist_program_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WishlistProgramModel {

 int get id; String get name; int get universityId; String get universityName; String? get universityLogoUrl; String? get feePerYear; int? get degreeId; String? get degreeName; int? get departmentId; String? get departmentName;
/// Create a copy of WishlistProgramModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WishlistProgramModelCopyWith<WishlistProgramModel> get copyWith => _$WishlistProgramModelCopyWithImpl<WishlistProgramModel>(this as WishlistProgramModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WishlistProgramModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.universityName, universityName) || other.universityName == universityName)&&(identical(other.universityLogoUrl, universityLogoUrl) || other.universityLogoUrl == universityLogoUrl)&&(identical(other.feePerYear, feePerYear) || other.feePerYear == feePerYear)&&(identical(other.degreeId, degreeId) || other.degreeId == degreeId)&&(identical(other.degreeName, degreeName) || other.degreeName == degreeName)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.departmentName, departmentName) || other.departmentName == departmentName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,universityId,universityName,universityLogoUrl,feePerYear,degreeId,degreeName,departmentId,departmentName);

@override
String toString() {
  return 'WishlistProgramModel(id: $id, name: $name, universityId: $universityId, universityName: $universityName, universityLogoUrl: $universityLogoUrl, feePerYear: $feePerYear, degreeId: $degreeId, degreeName: $degreeName, departmentId: $departmentId, departmentName: $departmentName)';
}


}

/// @nodoc
abstract mixin class $WishlistProgramModelCopyWith<$Res>  {
  factory $WishlistProgramModelCopyWith(WishlistProgramModel value, $Res Function(WishlistProgramModel) _then) = _$WishlistProgramModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, int universityId, String universityName, String? universityLogoUrl, String? feePerYear, int? degreeId, String? degreeName, int? departmentId, String? departmentName
});




}
/// @nodoc
class _$WishlistProgramModelCopyWithImpl<$Res>
    implements $WishlistProgramModelCopyWith<$Res> {
  _$WishlistProgramModelCopyWithImpl(this._self, this._then);

  final WishlistProgramModel _self;
  final $Res Function(WishlistProgramModel) _then;

/// Create a copy of WishlistProgramModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? universityId = null,Object? universityName = null,Object? universityLogoUrl = freezed,Object? feePerYear = freezed,Object? degreeId = freezed,Object? degreeName = freezed,Object? departmentId = freezed,Object? departmentName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,universityId: null == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as int,universityName: null == universityName ? _self.universityName : universityName // ignore: cast_nullable_to_non_nullable
as String,universityLogoUrl: freezed == universityLogoUrl ? _self.universityLogoUrl : universityLogoUrl // ignore: cast_nullable_to_non_nullable
as String?,feePerYear: freezed == feePerYear ? _self.feePerYear : feePerYear // ignore: cast_nullable_to_non_nullable
as String?,degreeId: freezed == degreeId ? _self.degreeId : degreeId // ignore: cast_nullable_to_non_nullable
as int?,degreeName: freezed == degreeName ? _self.degreeName : degreeName // ignore: cast_nullable_to_non_nullable
as String?,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int?,departmentName: freezed == departmentName ? _self.departmentName : departmentName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WishlistProgramModel].
extension WishlistProgramModelPatterns on WishlistProgramModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WishlistProgramModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WishlistProgramModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WishlistProgramModel value)  $default,){
final _that = this;
switch (_that) {
case _WishlistProgramModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WishlistProgramModel value)?  $default,){
final _that = this;
switch (_that) {
case _WishlistProgramModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  int universityId,  String universityName,  String? universityLogoUrl,  String? feePerYear,  int? degreeId,  String? degreeName,  int? departmentId,  String? departmentName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WishlistProgramModel() when $default != null:
return $default(_that.id,_that.name,_that.universityId,_that.universityName,_that.universityLogoUrl,_that.feePerYear,_that.degreeId,_that.degreeName,_that.departmentId,_that.departmentName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  int universityId,  String universityName,  String? universityLogoUrl,  String? feePerYear,  int? degreeId,  String? degreeName,  int? departmentId,  String? departmentName)  $default,) {final _that = this;
switch (_that) {
case _WishlistProgramModel():
return $default(_that.id,_that.name,_that.universityId,_that.universityName,_that.universityLogoUrl,_that.feePerYear,_that.degreeId,_that.degreeName,_that.departmentId,_that.departmentName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  int universityId,  String universityName,  String? universityLogoUrl,  String? feePerYear,  int? degreeId,  String? degreeName,  int? departmentId,  String? departmentName)?  $default,) {final _that = this;
switch (_that) {
case _WishlistProgramModel() when $default != null:
return $default(_that.id,_that.name,_that.universityId,_that.universityName,_that.universityLogoUrl,_that.feePerYear,_that.degreeId,_that.degreeName,_that.departmentId,_that.departmentName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _WishlistProgramModel implements WishlistProgramModel {
  const _WishlistProgramModel({required this.id, required this.name, required this.universityId, required this.universityName, this.universityLogoUrl, this.feePerYear, this.degreeId, this.degreeName, this.departmentId, this.departmentName});
  factory _WishlistProgramModel.fromJson(Map<String, dynamic> json) => _$WishlistProgramModelFromJson(json);

@override final  int id;
@override final  String name;
@override final  int universityId;
@override final  String universityName;
@override final  String? universityLogoUrl;
@override final  String? feePerYear;
@override final  int? degreeId;
@override final  String? degreeName;
@override final  int? departmentId;
@override final  String? departmentName;

/// Create a copy of WishlistProgramModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WishlistProgramModelCopyWith<_WishlistProgramModel> get copyWith => __$WishlistProgramModelCopyWithImpl<_WishlistProgramModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WishlistProgramModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.universityName, universityName) || other.universityName == universityName)&&(identical(other.universityLogoUrl, universityLogoUrl) || other.universityLogoUrl == universityLogoUrl)&&(identical(other.feePerYear, feePerYear) || other.feePerYear == feePerYear)&&(identical(other.degreeId, degreeId) || other.degreeId == degreeId)&&(identical(other.degreeName, degreeName) || other.degreeName == degreeName)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.departmentName, departmentName) || other.departmentName == departmentName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,universityId,universityName,universityLogoUrl,feePerYear,degreeId,degreeName,departmentId,departmentName);

@override
String toString() {
  return 'WishlistProgramModel(id: $id, name: $name, universityId: $universityId, universityName: $universityName, universityLogoUrl: $universityLogoUrl, feePerYear: $feePerYear, degreeId: $degreeId, degreeName: $degreeName, departmentId: $departmentId, departmentName: $departmentName)';
}


}

/// @nodoc
abstract mixin class _$WishlistProgramModelCopyWith<$Res> implements $WishlistProgramModelCopyWith<$Res> {
  factory _$WishlistProgramModelCopyWith(_WishlistProgramModel value, $Res Function(_WishlistProgramModel) _then) = __$WishlistProgramModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, int universityId, String universityName, String? universityLogoUrl, String? feePerYear, int? degreeId, String? degreeName, int? departmentId, String? departmentName
});




}
/// @nodoc
class __$WishlistProgramModelCopyWithImpl<$Res>
    implements _$WishlistProgramModelCopyWith<$Res> {
  __$WishlistProgramModelCopyWithImpl(this._self, this._then);

  final _WishlistProgramModel _self;
  final $Res Function(_WishlistProgramModel) _then;

/// Create a copy of WishlistProgramModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? universityId = null,Object? universityName = null,Object? universityLogoUrl = freezed,Object? feePerYear = freezed,Object? degreeId = freezed,Object? degreeName = freezed,Object? departmentId = freezed,Object? departmentName = freezed,}) {
  return _then(_WishlistProgramModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,universityId: null == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as int,universityName: null == universityName ? _self.universityName : universityName // ignore: cast_nullable_to_non_nullable
as String,universityLogoUrl: freezed == universityLogoUrl ? _self.universityLogoUrl : universityLogoUrl // ignore: cast_nullable_to_non_nullable
as String?,feePerYear: freezed == feePerYear ? _self.feePerYear : feePerYear // ignore: cast_nullable_to_non_nullable
as String?,degreeId: freezed == degreeId ? _self.degreeId : degreeId // ignore: cast_nullable_to_non_nullable
as int?,degreeName: freezed == degreeName ? _self.degreeName : degreeName // ignore: cast_nullable_to_non_nullable
as String?,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int?,departmentName: freezed == departmentName ? _self.departmentName : departmentName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
