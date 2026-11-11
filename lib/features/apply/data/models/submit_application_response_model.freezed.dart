// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'submit_application_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubmitApplicationResponseModel {

 String get id; String get uniId; String? get uniName; bool? get updated;
/// Create a copy of SubmitApplicationResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitApplicationResponseModelCopyWith<SubmitApplicationResponseModel> get copyWith => _$SubmitApplicationResponseModelCopyWithImpl<SubmitApplicationResponseModel>(this as SubmitApplicationResponseModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitApplicationResponseModel&&(identical(other.id, id) || other.id == id)&&(identical(other.uniId, uniId) || other.uniId == uniId)&&(identical(other.uniName, uniName) || other.uniName == uniName)&&(identical(other.updated, updated) || other.updated == updated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,uniId,uniName,updated);

@override
String toString() {
  return 'SubmitApplicationResponseModel(id: $id, uniId: $uniId, uniName: $uniName, updated: $updated)';
}


}

/// @nodoc
abstract mixin class $SubmitApplicationResponseModelCopyWith<$Res>  {
  factory $SubmitApplicationResponseModelCopyWith(SubmitApplicationResponseModel value, $Res Function(SubmitApplicationResponseModel) _then) = _$SubmitApplicationResponseModelCopyWithImpl;
@useResult
$Res call({
 String id, String uniId, String? uniName, bool? updated
});




}
/// @nodoc
class _$SubmitApplicationResponseModelCopyWithImpl<$Res>
    implements $SubmitApplicationResponseModelCopyWith<$Res> {
  _$SubmitApplicationResponseModelCopyWithImpl(this._self, this._then);

  final SubmitApplicationResponseModel _self;
  final $Res Function(SubmitApplicationResponseModel) _then;

/// Create a copy of SubmitApplicationResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? uniId = null,Object? uniName = freezed,Object? updated = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,uniId: null == uniId ? _self.uniId : uniId // ignore: cast_nullable_to_non_nullable
as String,uniName: freezed == uniName ? _self.uniName : uniName // ignore: cast_nullable_to_non_nullable
as String?,updated: freezed == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [SubmitApplicationResponseModel].
extension SubmitApplicationResponseModelPatterns on SubmitApplicationResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubmitApplicationResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmitApplicationResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubmitApplicationResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _SubmitApplicationResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubmitApplicationResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _SubmitApplicationResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String uniId,  String? uniName,  bool? updated)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmitApplicationResponseModel() when $default != null:
return $default(_that.id,_that.uniId,_that.uniName,_that.updated);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String uniId,  String? uniName,  bool? updated)  $default,) {final _that = this;
switch (_that) {
case _SubmitApplicationResponseModel():
return $default(_that.id,_that.uniId,_that.uniName,_that.updated);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String uniId,  String? uniName,  bool? updated)?  $default,) {final _that = this;
switch (_that) {
case _SubmitApplicationResponseModel() when $default != null:
return $default(_that.id,_that.uniId,_that.uniName,_that.updated);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _SubmitApplicationResponseModel extends SubmitApplicationResponseModel {
  const _SubmitApplicationResponseModel({required this.id, required this.uniId, this.uniName, this.updated}): super._();
  factory _SubmitApplicationResponseModel.fromJson(Map<String, dynamic> json) => _$SubmitApplicationResponseModelFromJson(json);

@override final  String id;
@override final  String uniId;
@override final  String? uniName;
@override final  bool? updated;

/// Create a copy of SubmitApplicationResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmitApplicationResponseModelCopyWith<_SubmitApplicationResponseModel> get copyWith => __$SubmitApplicationResponseModelCopyWithImpl<_SubmitApplicationResponseModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmitApplicationResponseModel&&(identical(other.id, id) || other.id == id)&&(identical(other.uniId, uniId) || other.uniId == uniId)&&(identical(other.uniName, uniName) || other.uniName == uniName)&&(identical(other.updated, updated) || other.updated == updated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,uniId,uniName,updated);

@override
String toString() {
  return 'SubmitApplicationResponseModel(id: $id, uniId: $uniId, uniName: $uniName, updated: $updated)';
}


}

/// @nodoc
abstract mixin class _$SubmitApplicationResponseModelCopyWith<$Res> implements $SubmitApplicationResponseModelCopyWith<$Res> {
  factory _$SubmitApplicationResponseModelCopyWith(_SubmitApplicationResponseModel value, $Res Function(_SubmitApplicationResponseModel) _then) = __$SubmitApplicationResponseModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String uniId, String? uniName, bool? updated
});




}
/// @nodoc
class __$SubmitApplicationResponseModelCopyWithImpl<$Res>
    implements _$SubmitApplicationResponseModelCopyWith<$Res> {
  __$SubmitApplicationResponseModelCopyWithImpl(this._self, this._then);

  final _SubmitApplicationResponseModel _self;
  final $Res Function(_SubmitApplicationResponseModel) _then;

/// Create a copy of SubmitApplicationResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? uniId = null,Object? uniName = freezed,Object? updated = freezed,}) {
  return _then(_SubmitApplicationResponseModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,uniId: null == uniId ? _self.uniId : uniId // ignore: cast_nullable_to_non_nullable
as String,uniName: freezed == uniName ? _self.uniName : uniName // ignore: cast_nullable_to_non_nullable
as String?,updated: freezed == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
