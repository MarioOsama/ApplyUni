// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'my_applications_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MyApplicationsModel {

 String? get fullName; String? get phone; String? get countryCode; List<ApplicationModel> get applications;
/// Create a copy of MyApplicationsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyApplicationsModelCopyWith<MyApplicationsModel> get copyWith => _$MyApplicationsModelCopyWithImpl<MyApplicationsModel>(this as MyApplicationsModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyApplicationsModel&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&const DeepCollectionEquality().equals(other.applications, applications));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fullName,phone,countryCode,const DeepCollectionEquality().hash(applications));



}

/// @nodoc
abstract mixin class $MyApplicationsModelCopyWith<$Res>  {
  factory $MyApplicationsModelCopyWith(MyApplicationsModel value, $Res Function(MyApplicationsModel) _then) = _$MyApplicationsModelCopyWithImpl;
@useResult
$Res call({
 String? fullName, String? phone, String? countryCode, List<ApplicationModel> applications
});




}
/// @nodoc
class _$MyApplicationsModelCopyWithImpl<$Res>
    implements $MyApplicationsModelCopyWith<$Res> {
  _$MyApplicationsModelCopyWithImpl(this._self, this._then);

  final MyApplicationsModel _self;
  final $Res Function(MyApplicationsModel) _then;

/// Create a copy of MyApplicationsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = freezed,Object? phone = freezed,Object? countryCode = freezed,Object? applications = null,}) {
  return _then(_self.copyWith(
fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,applications: null == applications ? _self.applications : applications // ignore: cast_nullable_to_non_nullable
as List<ApplicationModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [MyApplicationsModel].
extension MyApplicationsModelPatterns on MyApplicationsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyApplicationsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyApplicationsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyApplicationsModel value)  $default,){
final _that = this;
switch (_that) {
case _MyApplicationsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyApplicationsModel value)?  $default,){
final _that = this;
switch (_that) {
case _MyApplicationsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? fullName,  String? phone,  String? countryCode,  List<ApplicationModel> applications)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyApplicationsModel() when $default != null:
return $default(_that.fullName,_that.phone,_that.countryCode,_that.applications);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? fullName,  String? phone,  String? countryCode,  List<ApplicationModel> applications)  $default,) {final _that = this;
switch (_that) {
case _MyApplicationsModel():
return $default(_that.fullName,_that.phone,_that.countryCode,_that.applications);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? fullName,  String? phone,  String? countryCode,  List<ApplicationModel> applications)?  $default,) {final _that = this;
switch (_that) {
case _MyApplicationsModel() when $default != null:
return $default(_that.fullName,_that.phone,_that.countryCode,_that.applications);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MyApplicationsModel extends MyApplicationsModel {
  const _MyApplicationsModel({this.fullName, this.phone, this.countryCode, final  List<ApplicationModel> applications = const <ApplicationModel>[]}): _applications = applications,super._();
  factory _MyApplicationsModel.fromJson(Map<String, dynamic> json) => _$MyApplicationsModelFromJson(json);

@override final  String? fullName;
@override final  String? phone;
@override final  String? countryCode;
 final  List<ApplicationModel> _applications;
@override@JsonKey() List<ApplicationModel> get applications {
  if (_applications is EqualUnmodifiableListView) return _applications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_applications);
}


/// Create a copy of MyApplicationsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyApplicationsModelCopyWith<_MyApplicationsModel> get copyWith => __$MyApplicationsModelCopyWithImpl<_MyApplicationsModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyApplicationsModel&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&const DeepCollectionEquality().equals(other._applications, _applications));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fullName,phone,countryCode,const DeepCollectionEquality().hash(_applications));



}

/// @nodoc
abstract mixin class _$MyApplicationsModelCopyWith<$Res> implements $MyApplicationsModelCopyWith<$Res> {
  factory _$MyApplicationsModelCopyWith(_MyApplicationsModel value, $Res Function(_MyApplicationsModel) _then) = __$MyApplicationsModelCopyWithImpl;
@override @useResult
$Res call({
 String? fullName, String? phone, String? countryCode, List<ApplicationModel> applications
});




}
/// @nodoc
class __$MyApplicationsModelCopyWithImpl<$Res>
    implements _$MyApplicationsModelCopyWith<$Res> {
  __$MyApplicationsModelCopyWithImpl(this._self, this._then);

  final _MyApplicationsModel _self;
  final $Res Function(_MyApplicationsModel) _then;

/// Create a copy of MyApplicationsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = freezed,Object? phone = freezed,Object? countryCode = freezed,Object? applications = null,}) {
  return _then(_MyApplicationsModel(
fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,applications: null == applications ? _self._applications : applications // ignore: cast_nullable_to_non_nullable
as List<ApplicationModel>,
  ));
}


}

// dart format on
