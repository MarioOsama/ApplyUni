// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_account_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateAccountResponseModel {

 String get id; String get userName; String get email;
/// Create a copy of CreateAccountResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateAccountResponseModelCopyWith<CreateAccountResponseModel> get copyWith => _$CreateAccountResponseModelCopyWithImpl<CreateAccountResponseModel>(this as CreateAccountResponseModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateAccountResponseModel&&(identical(other.id, id) || other.id == id)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.email, email) || other.email == email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userName,email);



}

/// @nodoc
abstract mixin class $CreateAccountResponseModelCopyWith<$Res>  {
  factory $CreateAccountResponseModelCopyWith(CreateAccountResponseModel value, $Res Function(CreateAccountResponseModel) _then) = _$CreateAccountResponseModelCopyWithImpl;
@useResult
$Res call({
 String id, String userName, String email
});




}
/// @nodoc
class _$CreateAccountResponseModelCopyWithImpl<$Res>
    implements $CreateAccountResponseModelCopyWith<$Res> {
  _$CreateAccountResponseModelCopyWithImpl(this._self, this._then);

  final CreateAccountResponseModel _self;
  final $Res Function(CreateAccountResponseModel) _then;

/// Create a copy of CreateAccountResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userName = null,Object? email = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateAccountResponseModel].
extension CreateAccountResponseModelPatterns on CreateAccountResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateAccountResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateAccountResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateAccountResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _CreateAccountResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateAccountResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _CreateAccountResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userName,  String email)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateAccountResponseModel() when $default != null:
return $default(_that.id,_that.userName,_that.email);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userName,  String email)  $default,) {final _that = this;
switch (_that) {
case _CreateAccountResponseModel():
return $default(_that.id,_that.userName,_that.email);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userName,  String email)?  $default,) {final _that = this;
switch (_that) {
case _CreateAccountResponseModel() when $default != null:
return $default(_that.id,_that.userName,_that.email);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _CreateAccountResponseModel extends CreateAccountResponseModel {
  const _CreateAccountResponseModel({required this.id, required this.userName, required this.email}): super._();
  factory _CreateAccountResponseModel.fromJson(Map<String, dynamic> json) => _$CreateAccountResponseModelFromJson(json);

@override final  String id;
@override final  String userName;
@override final  String email;

/// Create a copy of CreateAccountResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateAccountResponseModelCopyWith<_CreateAccountResponseModel> get copyWith => __$CreateAccountResponseModelCopyWithImpl<_CreateAccountResponseModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateAccountResponseModel&&(identical(other.id, id) || other.id == id)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.email, email) || other.email == email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userName,email);



}

/// @nodoc
abstract mixin class _$CreateAccountResponseModelCopyWith<$Res> implements $CreateAccountResponseModelCopyWith<$Res> {
  factory _$CreateAccountResponseModelCopyWith(_CreateAccountResponseModel value, $Res Function(_CreateAccountResponseModel) _then) = __$CreateAccountResponseModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String userName, String email
});




}
/// @nodoc
class __$CreateAccountResponseModelCopyWithImpl<$Res>
    implements _$CreateAccountResponseModelCopyWith<$Res> {
  __$CreateAccountResponseModelCopyWithImpl(this._self, this._then);

  final _CreateAccountResponseModel _self;
  final $Res Function(_CreateAccountResponseModel) _then;

/// Create a copy of CreateAccountResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userName = null,Object? email = null,}) {
  return _then(_CreateAccountResponseModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
