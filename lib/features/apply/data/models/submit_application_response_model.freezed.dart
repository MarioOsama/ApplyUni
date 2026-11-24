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

 int get applicationId; List<SubmittedItemModel> get items;
/// Create a copy of SubmitApplicationResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitApplicationResponseModelCopyWith<SubmitApplicationResponseModel> get copyWith => _$SubmitApplicationResponseModelCopyWithImpl<SubmitApplicationResponseModel>(this as SubmitApplicationResponseModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitApplicationResponseModel&&(identical(other.applicationId, applicationId) || other.applicationId == applicationId)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,applicationId,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'SubmitApplicationResponseModel(applicationId: $applicationId, items: $items)';
}


}

/// @nodoc
abstract mixin class $SubmitApplicationResponseModelCopyWith<$Res>  {
  factory $SubmitApplicationResponseModelCopyWith(SubmitApplicationResponseModel value, $Res Function(SubmitApplicationResponseModel) _then) = _$SubmitApplicationResponseModelCopyWithImpl;
@useResult
$Res call({
 int applicationId, List<SubmittedItemModel> items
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
@pragma('vm:prefer-inline') @override $Res call({Object? applicationId = null,Object? items = null,}) {
  return _then(_self.copyWith(
applicationId: null == applicationId ? _self.applicationId : applicationId // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SubmittedItemModel>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int applicationId,  List<SubmittedItemModel> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmitApplicationResponseModel() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int applicationId,  List<SubmittedItemModel> items)  $default,) {final _that = this;
switch (_that) {
case _SubmitApplicationResponseModel():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int applicationId,  List<SubmittedItemModel> items)?  $default,) {final _that = this;
switch (_that) {
case _SubmitApplicationResponseModel() when $default != null:
return $default(_that.applicationId,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _SubmitApplicationResponseModel extends SubmitApplicationResponseModel {
  const _SubmitApplicationResponseModel({required this.applicationId, final  List<SubmittedItemModel> items = const <SubmittedItemModel>[]}): _items = items,super._();
  factory _SubmitApplicationResponseModel.fromJson(Map<String, dynamic> json) => _$SubmitApplicationResponseModelFromJson(json);

@override final  int applicationId;
 final  List<SubmittedItemModel> _items;
@override@JsonKey() List<SubmittedItemModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of SubmitApplicationResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmitApplicationResponseModelCopyWith<_SubmitApplicationResponseModel> get copyWith => __$SubmitApplicationResponseModelCopyWithImpl<_SubmitApplicationResponseModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmitApplicationResponseModel&&(identical(other.applicationId, applicationId) || other.applicationId == applicationId)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,applicationId,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'SubmitApplicationResponseModel(applicationId: $applicationId, items: $items)';
}


}

/// @nodoc
abstract mixin class _$SubmitApplicationResponseModelCopyWith<$Res> implements $SubmitApplicationResponseModelCopyWith<$Res> {
  factory _$SubmitApplicationResponseModelCopyWith(_SubmitApplicationResponseModel value, $Res Function(_SubmitApplicationResponseModel) _then) = __$SubmitApplicationResponseModelCopyWithImpl;
@override @useResult
$Res call({
 int applicationId, List<SubmittedItemModel> items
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
@override @pragma('vm:prefer-inline') $Res call({Object? applicationId = null,Object? items = null,}) {
  return _then(_SubmitApplicationResponseModel(
applicationId: null == applicationId ? _self.applicationId : applicationId // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SubmittedItemModel>,
  ));
}


}


/// @nodoc
mixin _$SubmittedItemModel {

 int get universityId; int? get programId; String? get programName; String? get universityName;
/// Create a copy of SubmittedItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmittedItemModelCopyWith<SubmittedItemModel> get copyWith => _$SubmittedItemModelCopyWithImpl<SubmittedItemModel>(this as SubmittedItemModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmittedItemModel&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.programName, programName) || other.programName == programName)&&(identical(other.universityName, universityName) || other.universityName == universityName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,universityId,programId,programName,universityName);

@override
String toString() {
  return 'SubmittedItemModel(universityId: $universityId, programId: $programId, programName: $programName, universityName: $universityName)';
}


}

/// @nodoc
abstract mixin class $SubmittedItemModelCopyWith<$Res>  {
  factory $SubmittedItemModelCopyWith(SubmittedItemModel value, $Res Function(SubmittedItemModel) _then) = _$SubmittedItemModelCopyWithImpl;
@useResult
$Res call({
 int universityId, int? programId, String? programName, String? universityName
});




}
/// @nodoc
class _$SubmittedItemModelCopyWithImpl<$Res>
    implements $SubmittedItemModelCopyWith<$Res> {
  _$SubmittedItemModelCopyWithImpl(this._self, this._then);

  final SubmittedItemModel _self;
  final $Res Function(SubmittedItemModel) _then;

/// Create a copy of SubmittedItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? universityId = null,Object? programId = freezed,Object? programName = freezed,Object? universityName = freezed,}) {
  return _then(_self.copyWith(
universityId: null == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as int,programId: freezed == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as int?,programName: freezed == programName ? _self.programName : programName // ignore: cast_nullable_to_non_nullable
as String?,universityName: freezed == universityName ? _self.universityName : universityName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SubmittedItemModel].
extension SubmittedItemModelPatterns on SubmittedItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubmittedItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmittedItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubmittedItemModel value)  $default,){
final _that = this;
switch (_that) {
case _SubmittedItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubmittedItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _SubmittedItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int universityId,  int? programId,  String? programName,  String? universityName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmittedItemModel() when $default != null:
return $default(_that.universityId,_that.programId,_that.programName,_that.universityName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int universityId,  int? programId,  String? programName,  String? universityName)  $default,) {final _that = this;
switch (_that) {
case _SubmittedItemModel():
return $default(_that.universityId,_that.programId,_that.programName,_that.universityName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int universityId,  int? programId,  String? programName,  String? universityName)?  $default,) {final _that = this;
switch (_that) {
case _SubmittedItemModel() when $default != null:
return $default(_that.universityId,_that.programId,_that.programName,_that.universityName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _SubmittedItemModel implements SubmittedItemModel {
  const _SubmittedItemModel({required this.universityId, this.programId, this.programName, this.universityName});
  factory _SubmittedItemModel.fromJson(Map<String, dynamic> json) => _$SubmittedItemModelFromJson(json);

@override final  int universityId;
@override final  int? programId;
@override final  String? programName;
@override final  String? universityName;

/// Create a copy of SubmittedItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmittedItemModelCopyWith<_SubmittedItemModel> get copyWith => __$SubmittedItemModelCopyWithImpl<_SubmittedItemModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmittedItemModel&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.programId, programId) || other.programId == programId)&&(identical(other.programName, programName) || other.programName == programName)&&(identical(other.universityName, universityName) || other.universityName == universityName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,universityId,programId,programName,universityName);

@override
String toString() {
  return 'SubmittedItemModel(universityId: $universityId, programId: $programId, programName: $programName, universityName: $universityName)';
}


}

/// @nodoc
abstract mixin class _$SubmittedItemModelCopyWith<$Res> implements $SubmittedItemModelCopyWith<$Res> {
  factory _$SubmittedItemModelCopyWith(_SubmittedItemModel value, $Res Function(_SubmittedItemModel) _then) = __$SubmittedItemModelCopyWithImpl;
@override @useResult
$Res call({
 int universityId, int? programId, String? programName, String? universityName
});




}
/// @nodoc
class __$SubmittedItemModelCopyWithImpl<$Res>
    implements _$SubmittedItemModelCopyWith<$Res> {
  __$SubmittedItemModelCopyWithImpl(this._self, this._then);

  final _SubmittedItemModel _self;
  final $Res Function(_SubmittedItemModel) _then;

/// Create a copy of SubmittedItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? universityId = null,Object? programId = freezed,Object? programName = freezed,Object? universityName = freezed,}) {
  return _then(_SubmittedItemModel(
universityId: null == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as int,programId: freezed == programId ? _self.programId : programId // ignore: cast_nullable_to_non_nullable
as int?,programName: freezed == programName ? _self.programName : programName // ignore: cast_nullable_to_non_nullable
as String?,universityName: freezed == universityName ? _self.universityName : universityName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
