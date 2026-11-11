// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'past_application_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PastApplicationModel {

 String get id; String? get fullName; String? get phone; String? get countryCode; String? get programId; String? get programName; String? get uniId; String? get uniName;
/// Create a copy of PastApplicationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PastApplicationModelCopyWith<PastApplicationModel> get copyWith => _$PastApplicationModelCopyWithImpl<PastApplicationModel>(this as PastApplicationModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PastApplicationModel&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.programName, programName) || other.programName == programName)&&(identical(other.uniId, uniId) || other.uniId == uniId)&&(identical(other.uniName, uniName) || other.uniName == uniName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fullName,phone,countryCode,programId,programName,uniId,uniName);



}

/// @nodoc
abstract mixin class $PastApplicationModelCopyWith<$Res>  {
  factory $PastApplicationModelCopyWith(PastApplicationModel value, $Res Function(PastApplicationModel) _then) = _$PastApplicationModelCopyWithImpl;
@useResult
$Res call({
 String id, String? fullName, String? phone, String? countryCode, String? programId, String? programName, String? uniId, String? uniName
});




}
/// @nodoc
class _$PastApplicationModelCopyWithImpl<$Res>
    implements $PastApplicationModelCopyWith<$Res> {
  _$PastApplicationModelCopyWithImpl(this._self, this._then);

  final PastApplicationModel _self;
  final $Res Function(PastApplicationModel) _then;

/// Create a copy of PastApplicationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = freezed,Object? phone = freezed,Object? countryCode = freezed,Object? programId = freezed,Object? programName = freezed,Object? uniId = freezed,Object? uniName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,programId: freezed == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as String?,programName: freezed == programName ? _self.programName : programName // ignore: cast_nullable_to_non_nullable
as String?,uniId: freezed == uniId ? _self.uniId : uniId // ignore: cast_nullable_to_non_nullable
as String?,uniName: freezed == uniName ? _self.uniName : uniName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PastApplicationModel].
extension PastApplicationModelPatterns on PastApplicationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PastApplicationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PastApplicationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PastApplicationModel value)  $default,){
final _that = this;
switch (_that) {
case _PastApplicationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PastApplicationModel value)?  $default,){
final _that = this;
switch (_that) {
case _PastApplicationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? fullName,  String? phone,  String? countryCode,  String? programId,  String? programName,  String? uniId,  String? uniName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PastApplicationModel() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.countryCode,_that.programId,_that.programName,_that.uniId,_that.uniName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? fullName,  String? phone,  String? countryCode,  String? programId,  String? programName,  String? uniId,  String? uniName)  $default,) {final _that = this;
switch (_that) {
case _PastApplicationModel():
return $default(_that.id,_that.fullName,_that.phone,_that.countryCode,_that.programId,_that.programName,_that.uniId,_that.uniName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? fullName,  String? phone,  String? countryCode,  String? programId,  String? programName,  String? uniId,  String? uniName)?  $default,) {final _that = this;
switch (_that) {
case _PastApplicationModel() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.countryCode,_that.programId,_that.programName,_that.uniId,_that.uniName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PastApplicationModel extends PastApplicationModel {
  const _PastApplicationModel({required this.id, this.fullName, this.phone, this.countryCode, this.programId, this.programName, this.uniId, this.uniName}): super._();
  factory _PastApplicationModel.fromJson(Map<String, dynamic> json) => _$PastApplicationModelFromJson(json);

@override final  String id;
@override final  String? fullName;
@override final  String? phone;
@override final  String? countryCode;
@override final  String? programId;
@override final  String? programName;
@override final  String? uniId;
@override final  String? uniName;

/// Create a copy of PastApplicationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PastApplicationModelCopyWith<_PastApplicationModel> get copyWith => __$PastApplicationModelCopyWithImpl<_PastApplicationModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PastApplicationModel&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.programName, programName) || other.programName == programName)&&(identical(other.uniId, uniId) || other.uniId == uniId)&&(identical(other.uniName, uniName) || other.uniName == uniName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fullName,phone,countryCode,programId,programName,uniId,uniName);



}

/// @nodoc
abstract mixin class _$PastApplicationModelCopyWith<$Res> implements $PastApplicationModelCopyWith<$Res> {
  factory _$PastApplicationModelCopyWith(_PastApplicationModel value, $Res Function(_PastApplicationModel) _then) = __$PastApplicationModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String? fullName, String? phone, String? countryCode, String? programId, String? programName, String? uniId, String? uniName
});




}
/// @nodoc
class __$PastApplicationModelCopyWithImpl<$Res>
    implements _$PastApplicationModelCopyWith<$Res> {
  __$PastApplicationModelCopyWithImpl(this._self, this._then);

  final _PastApplicationModel _self;
  final $Res Function(_PastApplicationModel) _then;

/// Create a copy of PastApplicationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = freezed,Object? phone = freezed,Object? countryCode = freezed,Object? programId = freezed,Object? programName = freezed,Object? uniId = freezed,Object? uniName = freezed,}) {
  return _then(_PastApplicationModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,programId: freezed == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as String?,programName: freezed == programName ? _self.programName : programName // ignore: cast_nullable_to_non_nullable
as String?,uniId: freezed == uniId ? _self.uniId : uniId // ignore: cast_nullable_to_non_nullable
as String?,uniName: freezed == uniName ? _self.uniName : uniName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
