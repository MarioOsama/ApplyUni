// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'apply_country_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApplyCountryModel {

 String get id; String get name; String? get iso; String? get phoneCode;
/// Create a copy of ApplyCountryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplyCountryModelCopyWith<ApplyCountryModel> get copyWith => _$ApplyCountryModelCopyWithImpl<ApplyCountryModel>(this as ApplyCountryModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplyCountryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.iso, iso) || other.iso == iso)&&(identical(other.phoneCode, phoneCode) || other.phoneCode == phoneCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,iso,phoneCode);

@override
String toString() {
  return 'ApplyCountryModel(id: $id, name: $name, iso: $iso, phoneCode: $phoneCode)';
}


}

/// @nodoc
abstract mixin class $ApplyCountryModelCopyWith<$Res>  {
  factory $ApplyCountryModelCopyWith(ApplyCountryModel value, $Res Function(ApplyCountryModel) _then) = _$ApplyCountryModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? iso, String? phoneCode
});




}
/// @nodoc
class _$ApplyCountryModelCopyWithImpl<$Res>
    implements $ApplyCountryModelCopyWith<$Res> {
  _$ApplyCountryModelCopyWithImpl(this._self, this._then);

  final ApplyCountryModel _self;
  final $Res Function(ApplyCountryModel) _then;

/// Create a copy of ApplyCountryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? iso = freezed,Object? phoneCode = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,iso: freezed == iso ? _self.iso : iso // ignore: cast_nullable_to_non_nullable
as String?,phoneCode: freezed == phoneCode ? _self.phoneCode : phoneCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ApplyCountryModel].
extension ApplyCountryModelPatterns on ApplyCountryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApplyCountryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApplyCountryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApplyCountryModel value)  $default,){
final _that = this;
switch (_that) {
case _ApplyCountryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApplyCountryModel value)?  $default,){
final _that = this;
switch (_that) {
case _ApplyCountryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? iso,  String? phoneCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApplyCountryModel() when $default != null:
return $default(_that.id,_that.name,_that.iso,_that.phoneCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? iso,  String? phoneCode)  $default,) {final _that = this;
switch (_that) {
case _ApplyCountryModel():
return $default(_that.id,_that.name,_that.iso,_that.phoneCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? iso,  String? phoneCode)?  $default,) {final _that = this;
switch (_that) {
case _ApplyCountryModel() when $default != null:
return $default(_that.id,_that.name,_that.iso,_that.phoneCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ApplyCountryModel extends ApplyCountryModel {
  const _ApplyCountryModel({required this.id, this.name = '', this.iso, this.phoneCode}): super._();
  factory _ApplyCountryModel.fromJson(Map<String, dynamic> json) => _$ApplyCountryModelFromJson(json);

@override final  String id;
@override@JsonKey() final  String name;
@override final  String? iso;
@override final  String? phoneCode;

/// Create a copy of ApplyCountryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApplyCountryModelCopyWith<_ApplyCountryModel> get copyWith => __$ApplyCountryModelCopyWithImpl<_ApplyCountryModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApplyCountryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.iso, iso) || other.iso == iso)&&(identical(other.phoneCode, phoneCode) || other.phoneCode == phoneCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,iso,phoneCode);

@override
String toString() {
  return 'ApplyCountryModel(id: $id, name: $name, iso: $iso, phoneCode: $phoneCode)';
}


}

/// @nodoc
abstract mixin class _$ApplyCountryModelCopyWith<$Res> implements $ApplyCountryModelCopyWith<$Res> {
  factory _$ApplyCountryModelCopyWith(_ApplyCountryModel value, $Res Function(_ApplyCountryModel) _then) = __$ApplyCountryModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? iso, String? phoneCode
});




}
/// @nodoc
class __$ApplyCountryModelCopyWithImpl<$Res>
    implements _$ApplyCountryModelCopyWith<$Res> {
  __$ApplyCountryModelCopyWithImpl(this._self, this._then);

  final _ApplyCountryModel _self;
  final $Res Function(_ApplyCountryModel) _then;

/// Create a copy of ApplyCountryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? iso = freezed,Object? phoneCode = freezed,}) {
  return _then(_ApplyCountryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,iso: freezed == iso ? _self.iso : iso // ignore: cast_nullable_to_non_nullable
as String?,phoneCode: freezed == phoneCode ? _self.phoneCode : phoneCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
