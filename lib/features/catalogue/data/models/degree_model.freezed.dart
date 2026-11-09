// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'degree_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DegreeModel {

 int get id; String get name; String? get nameAr;
/// Create a copy of DegreeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DegreeModelCopyWith<DegreeModel> get copyWith => _$DegreeModelCopyWithImpl<DegreeModel>(this as DegreeModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DegreeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,nameAr);

@override
String toString() {
  return 'DegreeModel(id: $id, name: $name, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $DegreeModelCopyWith<$Res>  {
  factory $DegreeModelCopyWith(DegreeModel value, $Res Function(DegreeModel) _then) = _$DegreeModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? nameAr
});




}
/// @nodoc
class _$DegreeModelCopyWithImpl<$Res>
    implements $DegreeModelCopyWith<$Res> {
  _$DegreeModelCopyWithImpl(this._self, this._then);

  final DegreeModel _self;
  final $Res Function(DegreeModel) _then;

/// Create a copy of DegreeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? nameAr = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DegreeModel].
extension DegreeModelPatterns on DegreeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DegreeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DegreeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DegreeModel value)  $default,){
final _that = this;
switch (_that) {
case _DegreeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DegreeModel value)?  $default,){
final _that = this;
switch (_that) {
case _DegreeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? nameAr)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DegreeModel() when $default != null:
return $default(_that.id,_that.name,_that.nameAr);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? nameAr)  $default,) {final _that = this;
switch (_that) {
case _DegreeModel():
return $default(_that.id,_that.name,_that.nameAr);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? nameAr)?  $default,) {final _that = this;
switch (_that) {
case _DegreeModel() when $default != null:
return $default(_that.id,_that.name,_that.nameAr);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DegreeModel extends DegreeModel {
  const _DegreeModel({required this.id, required this.name, this.nameAr}): super._();
  factory _DegreeModel.fromJson(Map<String, dynamic> json) => _$DegreeModelFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? nameAr;

/// Create a copy of DegreeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DegreeModelCopyWith<_DegreeModel> get copyWith => __$DegreeModelCopyWithImpl<_DegreeModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DegreeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,nameAr);

@override
String toString() {
  return 'DegreeModel(id: $id, name: $name, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$DegreeModelCopyWith<$Res> implements $DegreeModelCopyWith<$Res> {
  factory _$DegreeModelCopyWith(_DegreeModel value, $Res Function(_DegreeModel) _then) = __$DegreeModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? nameAr
});




}
/// @nodoc
class __$DegreeModelCopyWithImpl<$Res>
    implements _$DegreeModelCopyWith<$Res> {
  __$DegreeModelCopyWithImpl(this._self, this._then);

  final _DegreeModel _self;
  final $Res Function(_DegreeModel) _then;

/// Create a copy of DegreeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? nameAr = freezed,}) {
  return _then(_DegreeModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
