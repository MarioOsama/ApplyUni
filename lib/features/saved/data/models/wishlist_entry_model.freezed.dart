// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wishlist_entry_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WishlistEntryModel {

 int get id; int get programId; String get createdDate;
/// Create a copy of WishlistEntryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WishlistEntryModelCopyWith<WishlistEntryModel> get copyWith => _$WishlistEntryModelCopyWithImpl<WishlistEntryModel>(this as WishlistEntryModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WishlistEntryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,programId,createdDate);

@override
String toString() {
  return 'WishlistEntryModel(id: $id, programId: $programId, createdDate: $createdDate)';
}


}

/// @nodoc
abstract mixin class $WishlistEntryModelCopyWith<$Res>  {
  factory $WishlistEntryModelCopyWith(WishlistEntryModel value, $Res Function(WishlistEntryModel) _then) = _$WishlistEntryModelCopyWithImpl;
@useResult
$Res call({
 int id, int programId, String createdDate
});




}
/// @nodoc
class _$WishlistEntryModelCopyWithImpl<$Res>
    implements $WishlistEntryModelCopyWith<$Res> {
  _$WishlistEntryModelCopyWithImpl(this._self, this._then);

  final WishlistEntryModel _self;
  final $Res Function(WishlistEntryModel) _then;

/// Create a copy of WishlistEntryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? programId = null,Object? createdDate = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,programId: null == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as int,createdDate: null == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WishlistEntryModel].
extension WishlistEntryModelPatterns on WishlistEntryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WishlistEntryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WishlistEntryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WishlistEntryModel value)  $default,){
final _that = this;
switch (_that) {
case _WishlistEntryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WishlistEntryModel value)?  $default,){
final _that = this;
switch (_that) {
case _WishlistEntryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int programId,  String createdDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WishlistEntryModel() when $default != null:
return $default(_that.id,_that.programId,_that.createdDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int programId,  String createdDate)  $default,) {final _that = this;
switch (_that) {
case _WishlistEntryModel():
return $default(_that.id,_that.programId,_that.createdDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int programId,  String createdDate)?  $default,) {final _that = this;
switch (_that) {
case _WishlistEntryModel() when $default != null:
return $default(_that.id,_that.programId,_that.createdDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _WishlistEntryModel extends WishlistEntryModel {
  const _WishlistEntryModel({required this.id, required this.programId, required this.createdDate}): super._();
  factory _WishlistEntryModel.fromJson(Map<String, dynamic> json) => _$WishlistEntryModelFromJson(json);

@override final  int id;
@override final  int programId;
@override final  String createdDate;

/// Create a copy of WishlistEntryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WishlistEntryModelCopyWith<_WishlistEntryModel> get copyWith => __$WishlistEntryModelCopyWithImpl<_WishlistEntryModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WishlistEntryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.createdDate, createdDate) || other.createdDate == createdDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,programId,createdDate);

@override
String toString() {
  return 'WishlistEntryModel(id: $id, programId: $programId, createdDate: $createdDate)';
}


}

/// @nodoc
abstract mixin class _$WishlistEntryModelCopyWith<$Res> implements $WishlistEntryModelCopyWith<$Res> {
  factory _$WishlistEntryModelCopyWith(_WishlistEntryModel value, $Res Function(_WishlistEntryModel) _then) = __$WishlistEntryModelCopyWithImpl;
@override @useResult
$Res call({
 int id, int programId, String createdDate
});




}
/// @nodoc
class __$WishlistEntryModelCopyWithImpl<$Res>
    implements _$WishlistEntryModelCopyWith<$Res> {
  __$WishlistEntryModelCopyWithImpl(this._self, this._then);

  final _WishlistEntryModel _self;
  final $Res Function(_WishlistEntryModel) _then;

/// Create a copy of WishlistEntryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? programId = null,Object? createdDate = null,}) {
  return _then(_WishlistEntryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,programId: null == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as int,createdDate: null == createdDate ? _self.createdDate : createdDate // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
