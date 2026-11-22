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

 int get applicationId; List<PastApplicationItemModel> get items;
/// Create a copy of PastApplicationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PastApplicationModelCopyWith<PastApplicationModel> get copyWith => _$PastApplicationModelCopyWithImpl<PastApplicationModel>(this as PastApplicationModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PastApplicationModel&&(identical(other.applicationId, applicationId) || other.applicationId == applicationId)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,applicationId,const DeepCollectionEquality().hash(items));



}

/// @nodoc
abstract mixin class $PastApplicationModelCopyWith<$Res>  {
  factory $PastApplicationModelCopyWith(PastApplicationModel value, $Res Function(PastApplicationModel) _then) = _$PastApplicationModelCopyWithImpl;
@useResult
$Res call({
 int applicationId, List<PastApplicationItemModel> items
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
@pragma('vm:prefer-inline') @override $Res call({Object? applicationId = null,Object? items = null,}) {
  return _then(_self.copyWith(
applicationId: null == applicationId ? _self.applicationId : applicationId // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PastApplicationItemModel>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int applicationId,  List<PastApplicationItemModel> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PastApplicationModel() when $default != null:
return $default(_that.applicationId,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int applicationId,  List<PastApplicationItemModel> items)  $default,) {final _that = this;
switch (_that) {
case _PastApplicationModel():
return $default(_that.applicationId,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int applicationId,  List<PastApplicationItemModel> items)?  $default,) {final _that = this;
switch (_that) {
case _PastApplicationModel() when $default != null:
return $default(_that.applicationId,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PastApplicationModel extends PastApplicationModel {
  const _PastApplicationModel({required this.applicationId, final  List<PastApplicationItemModel> items = const <PastApplicationItemModel>[]}): _items = items,super._();
  factory _PastApplicationModel.fromJson(Map<String, dynamic> json) => _$PastApplicationModelFromJson(json);

@override final  int applicationId;
 final  List<PastApplicationItemModel> _items;
@override@JsonKey() List<PastApplicationItemModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of PastApplicationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PastApplicationModelCopyWith<_PastApplicationModel> get copyWith => __$PastApplicationModelCopyWithImpl<_PastApplicationModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PastApplicationModel&&(identical(other.applicationId, applicationId) || other.applicationId == applicationId)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,applicationId,const DeepCollectionEquality().hash(_items));



}

/// @nodoc
abstract mixin class _$PastApplicationModelCopyWith<$Res> implements $PastApplicationModelCopyWith<$Res> {
  factory _$PastApplicationModelCopyWith(_PastApplicationModel value, $Res Function(_PastApplicationModel) _then) = __$PastApplicationModelCopyWithImpl;
@override @useResult
$Res call({
 int applicationId, List<PastApplicationItemModel> items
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
@override @pragma('vm:prefer-inline') $Res call({Object? applicationId = null,Object? items = null,}) {
  return _then(_PastApplicationModel(
applicationId: null == applicationId ? _self.applicationId : applicationId // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PastApplicationItemModel>,
  ));
}


}


/// @nodoc
mixin _$PastApplicationItemModel {

 int? get programId; String? get programName; int? get universityId;
/// Create a copy of PastApplicationItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PastApplicationItemModelCopyWith<PastApplicationItemModel> get copyWith => _$PastApplicationItemModelCopyWithImpl<PastApplicationItemModel>(this as PastApplicationItemModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PastApplicationItemModel&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.programName, programName) || other.programName == programName)&&(identical(other.universityId, universityId) || other.universityId == universityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,programId,programName,universityId);

@override
String toString() {
  return 'PastApplicationItemModel(programId: $programId, programName: $programName, universityId: $universityId)';
}


}

/// @nodoc
abstract mixin class $PastApplicationItemModelCopyWith<$Res>  {
  factory $PastApplicationItemModelCopyWith(PastApplicationItemModel value, $Res Function(PastApplicationItemModel) _then) = _$PastApplicationItemModelCopyWithImpl;
@useResult
$Res call({
 int? programId, String? programName, int? universityId
});




}
/// @nodoc
class _$PastApplicationItemModelCopyWithImpl<$Res>
    implements $PastApplicationItemModelCopyWith<$Res> {
  _$PastApplicationItemModelCopyWithImpl(this._self, this._then);

  final PastApplicationItemModel _self;
  final $Res Function(PastApplicationItemModel) _then;

/// Create a copy of PastApplicationItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? programId = freezed,Object? programName = freezed,Object? universityId = freezed,}) {
  return _then(_self.copyWith(
programId: freezed == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as int?,programName: freezed == programName ? _self.programName : programName // ignore: cast_nullable_to_non_nullable
as String?,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PastApplicationItemModel].
extension PastApplicationItemModelPatterns on PastApplicationItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PastApplicationItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PastApplicationItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PastApplicationItemModel value)  $default,){
final _that = this;
switch (_that) {
case _PastApplicationItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PastApplicationItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _PastApplicationItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? programId,  String? programName,  int? universityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PastApplicationItemModel() when $default != null:
return $default(_that.programId,_that.programName,_that.universityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? programId,  String? programName,  int? universityId)  $default,) {final _that = this;
switch (_that) {
case _PastApplicationItemModel():
return $default(_that.programId,_that.programName,_that.universityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? programId,  String? programName,  int? universityId)?  $default,) {final _that = this;
switch (_that) {
case _PastApplicationItemModel() when $default != null:
return $default(_that.programId,_that.programName,_that.universityId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PastApplicationItemModel implements PastApplicationItemModel {
  const _PastApplicationItemModel({this.programId, this.programName, this.universityId});
  factory _PastApplicationItemModel.fromJson(Map<String, dynamic> json) => _$PastApplicationItemModelFromJson(json);

@override final  int? programId;
@override final  String? programName;
@override final  int? universityId;

/// Create a copy of PastApplicationItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PastApplicationItemModelCopyWith<_PastApplicationItemModel> get copyWith => __$PastApplicationItemModelCopyWithImpl<_PastApplicationItemModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PastApplicationItemModel&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.programName, programName) || other.programName == programName)&&(identical(other.universityId, universityId) || other.universityId == universityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,programId,programName,universityId);

@override
String toString() {
  return 'PastApplicationItemModel(programId: $programId, programName: $programName, universityId: $universityId)';
}


}

/// @nodoc
abstract mixin class _$PastApplicationItemModelCopyWith<$Res> implements $PastApplicationItemModelCopyWith<$Res> {
  factory _$PastApplicationItemModelCopyWith(_PastApplicationItemModel value, $Res Function(_PastApplicationItemModel) _then) = __$PastApplicationItemModelCopyWithImpl;
@override @useResult
$Res call({
 int? programId, String? programName, int? universityId
});




}
/// @nodoc
class __$PastApplicationItemModelCopyWithImpl<$Res>
    implements _$PastApplicationItemModelCopyWith<$Res> {
  __$PastApplicationItemModelCopyWithImpl(this._self, this._then);

  final _PastApplicationItemModel _self;
  final $Res Function(_PastApplicationItemModel) _then;

/// Create a copy of PastApplicationItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? programId = freezed,Object? programName = freezed,Object? universityId = freezed,}) {
  return _then(_PastApplicationItemModel(
programId: freezed == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as int?,programName: freezed == programName ? _self.programName : programName // ignore: cast_nullable_to_non_nullable
as String?,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
