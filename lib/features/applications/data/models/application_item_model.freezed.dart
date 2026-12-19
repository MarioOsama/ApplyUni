// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'application_item_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApplicationItemModel {

 int get programId; int get universityId; String? get programName; String? get universityName; String? get universityLogoUrl;
/// Create a copy of ApplicationItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplicationItemModelCopyWith<ApplicationItemModel> get copyWith => _$ApplicationItemModelCopyWithImpl<ApplicationItemModel>(this as ApplicationItemModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationItemModel&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.programName, programName) || other.programName == programName)&&(identical(other.universityName, universityName) || other.universityName == universityName)&&(identical(other.universityLogoUrl, universityLogoUrl) || other.universityLogoUrl == universityLogoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,programId,universityId,programName,universityName,universityLogoUrl);



}

/// @nodoc
abstract mixin class $ApplicationItemModelCopyWith<$Res>  {
  factory $ApplicationItemModelCopyWith(ApplicationItemModel value, $Res Function(ApplicationItemModel) _then) = _$ApplicationItemModelCopyWithImpl;
@useResult
$Res call({
 int programId, int universityId, String? programName, String? universityName, String? universityLogoUrl
});




}
/// @nodoc
class _$ApplicationItemModelCopyWithImpl<$Res>
    implements $ApplicationItemModelCopyWith<$Res> {
  _$ApplicationItemModelCopyWithImpl(this._self, this._then);

  final ApplicationItemModel _self;
  final $Res Function(ApplicationItemModel) _then;

/// Create a copy of ApplicationItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? programId = null,Object? universityId = null,Object? programName = freezed,Object? universityName = freezed,Object? universityLogoUrl = freezed,}) {
  return _then(_self.copyWith(
programId: null == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as int,universityId: null == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as int,programName: freezed == programName ? _self.programName : programName // ignore: cast_nullable_to_non_nullable
as String?,universityName: freezed == universityName ? _self.universityName : universityName // ignore: cast_nullable_to_non_nullable
as String?,universityLogoUrl: freezed == universityLogoUrl ? _self.universityLogoUrl : universityLogoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ApplicationItemModel].
extension ApplicationItemModelPatterns on ApplicationItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApplicationItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApplicationItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApplicationItemModel value)  $default,){
final _that = this;
switch (_that) {
case _ApplicationItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApplicationItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _ApplicationItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int programId,  int universityId,  String? programName,  String? universityName,  String? universityLogoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApplicationItemModel() when $default != null:
return $default(_that.programId,_that.universityId,_that.programName,_that.universityName,_that.universityLogoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int programId,  int universityId,  String? programName,  String? universityName,  String? universityLogoUrl)  $default,) {final _that = this;
switch (_that) {
case _ApplicationItemModel():
return $default(_that.programId,_that.universityId,_that.programName,_that.universityName,_that.universityLogoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int programId,  int universityId,  String? programName,  String? universityName,  String? universityLogoUrl)?  $default,) {final _that = this;
switch (_that) {
case _ApplicationItemModel() when $default != null:
return $default(_that.programId,_that.universityId,_that.programName,_that.universityName,_that.universityLogoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ApplicationItemModel extends ApplicationItemModel {
  const _ApplicationItemModel({required this.programId, required this.universityId, this.programName, this.universityName, this.universityLogoUrl}): super._();
  factory _ApplicationItemModel.fromJson(Map<String, dynamic> json) => _$ApplicationItemModelFromJson(json);

@override final  int programId;
@override final  int universityId;
@override final  String? programName;
@override final  String? universityName;
@override final  String? universityLogoUrl;

/// Create a copy of ApplicationItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApplicationItemModelCopyWith<_ApplicationItemModel> get copyWith => __$ApplicationItemModelCopyWithImpl<_ApplicationItemModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApplicationItemModel&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.programName, programName) || other.programName == programName)&&(identical(other.universityName, universityName) || other.universityName == universityName)&&(identical(other.universityLogoUrl, universityLogoUrl) || other.universityLogoUrl == universityLogoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,programId,universityId,programName,universityName,universityLogoUrl);



}

/// @nodoc
abstract mixin class _$ApplicationItemModelCopyWith<$Res> implements $ApplicationItemModelCopyWith<$Res> {
  factory _$ApplicationItemModelCopyWith(_ApplicationItemModel value, $Res Function(_ApplicationItemModel) _then) = __$ApplicationItemModelCopyWithImpl;
@override @useResult
$Res call({
 int programId, int universityId, String? programName, String? universityName, String? universityLogoUrl
});




}
/// @nodoc
class __$ApplicationItemModelCopyWithImpl<$Res>
    implements _$ApplicationItemModelCopyWith<$Res> {
  __$ApplicationItemModelCopyWithImpl(this._self, this._then);

  final _ApplicationItemModel _self;
  final $Res Function(_ApplicationItemModel) _then;

/// Create a copy of ApplicationItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? programId = null,Object? universityId = null,Object? programName = freezed,Object? universityName = freezed,Object? universityLogoUrl = freezed,}) {
  return _then(_ApplicationItemModel(
programId: null == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as int,universityId: null == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as int,programName: freezed == programName ? _self.programName : programName // ignore: cast_nullable_to_non_nullable
as String?,universityName: freezed == universityName ? _self.universityName : universityName // ignore: cast_nullable_to_non_nullable
as String?,universityLogoUrl: freezed == universityLogoUrl ? _self.universityLogoUrl : universityLogoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
