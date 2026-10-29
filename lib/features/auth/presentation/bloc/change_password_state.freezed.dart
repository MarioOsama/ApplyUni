// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'change_password_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChangePasswordState {

 RequiredPasswordInput get current; ChangedPasswordInput get newPassword; ConfirmedPasswordInput get confirmation; Set<ChangePasswordField> get touched; FormzSubmissionStatus get status; ChangePasswordError? get error; Duration? get waitRemaining;
/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangePasswordStateCopyWith<ChangePasswordState> get copyWith => _$ChangePasswordStateCopyWithImpl<ChangePasswordState>(this as ChangePasswordState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangePasswordState&&(identical(other.current, current) || other.current == current)&&(identical(other.newPassword, newPassword) || other.newPassword == newPassword)&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&const DeepCollectionEquality().equals(other.touched, touched)&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.waitRemaining, waitRemaining) || other.waitRemaining == waitRemaining));
}


@override
int get hashCode => Object.hash(runtimeType,current,newPassword,confirmation,const DeepCollectionEquality().hash(touched),status,error,waitRemaining);



}

/// @nodoc
abstract mixin class $ChangePasswordStateCopyWith<$Res>  {
  factory $ChangePasswordStateCopyWith(ChangePasswordState value, $Res Function(ChangePasswordState) _then) = _$ChangePasswordStateCopyWithImpl;
@useResult
$Res call({
 RequiredPasswordInput current, ChangedPasswordInput newPassword, ConfirmedPasswordInput confirmation, Set<ChangePasswordField> touched, FormzSubmissionStatus status, ChangePasswordError? error, Duration? waitRemaining
});




}
/// @nodoc
class _$ChangePasswordStateCopyWithImpl<$Res>
    implements $ChangePasswordStateCopyWith<$Res> {
  _$ChangePasswordStateCopyWithImpl(this._self, this._then);

  final ChangePasswordState _self;
  final $Res Function(ChangePasswordState) _then;

/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = null,Object? newPassword = null,Object? confirmation = null,Object? touched = null,Object? status = null,Object? error = freezed,Object? waitRemaining = freezed,}) {
  return _then(_self.copyWith(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as RequiredPasswordInput,newPassword: null == newPassword ? _self.newPassword : newPassword // ignore: cast_nullable_to_non_nullable
as ChangedPasswordInput,confirmation: null == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as ConfirmedPasswordInput,touched: null == touched ? _self.touched : touched // ignore: cast_nullable_to_non_nullable
as Set<ChangePasswordField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ChangePasswordError?,waitRemaining: freezed == waitRemaining ? _self.waitRemaining : waitRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChangePasswordState].
extension ChangePasswordStatePatterns on ChangePasswordState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChangePasswordState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChangePasswordState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChangePasswordState value)  $default,){
final _that = this;
switch (_that) {
case _ChangePasswordState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChangePasswordState value)?  $default,){
final _that = this;
switch (_that) {
case _ChangePasswordState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequiredPasswordInput current,  ChangedPasswordInput newPassword,  ConfirmedPasswordInput confirmation,  Set<ChangePasswordField> touched,  FormzSubmissionStatus status,  ChangePasswordError? error,  Duration? waitRemaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChangePasswordState() when $default != null:
return $default(_that.current,_that.newPassword,_that.confirmation,_that.touched,_that.status,_that.error,_that.waitRemaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequiredPasswordInput current,  ChangedPasswordInput newPassword,  ConfirmedPasswordInput confirmation,  Set<ChangePasswordField> touched,  FormzSubmissionStatus status,  ChangePasswordError? error,  Duration? waitRemaining)  $default,) {final _that = this;
switch (_that) {
case _ChangePasswordState():
return $default(_that.current,_that.newPassword,_that.confirmation,_that.touched,_that.status,_that.error,_that.waitRemaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequiredPasswordInput current,  ChangedPasswordInput newPassword,  ConfirmedPasswordInput confirmation,  Set<ChangePasswordField> touched,  FormzSubmissionStatus status,  ChangePasswordError? error,  Duration? waitRemaining)?  $default,) {final _that = this;
switch (_that) {
case _ChangePasswordState() when $default != null:
return $default(_that.current,_that.newPassword,_that.confirmation,_that.touched,_that.status,_that.error,_that.waitRemaining);case _:
  return null;

}
}

}

/// @nodoc


class _ChangePasswordState extends ChangePasswordState {
  const _ChangePasswordState({this.current = const RequiredPasswordInput.pure(), this.newPassword = const ChangedPasswordInput.pure(), this.confirmation = const ConfirmedPasswordInput.pure(), final  Set<ChangePasswordField> touched = const <ChangePasswordField>{}, this.status = FormzSubmissionStatus.initial, this.error, this.waitRemaining}): _touched = touched,super._();
  

@override@JsonKey() final  RequiredPasswordInput current;
@override@JsonKey() final  ChangedPasswordInput newPassword;
@override@JsonKey() final  ConfirmedPasswordInput confirmation;
 final  Set<ChangePasswordField> _touched;
@override@JsonKey() Set<ChangePasswordField> get touched {
  if (_touched is EqualUnmodifiableSetView) return _touched;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_touched);
}

@override@JsonKey() final  FormzSubmissionStatus status;
@override final  ChangePasswordError? error;
@override final  Duration? waitRemaining;

/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangePasswordStateCopyWith<_ChangePasswordState> get copyWith => __$ChangePasswordStateCopyWithImpl<_ChangePasswordState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangePasswordState&&(identical(other.current, current) || other.current == current)&&(identical(other.newPassword, newPassword) || other.newPassword == newPassword)&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&const DeepCollectionEquality().equals(other._touched, _touched)&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.waitRemaining, waitRemaining) || other.waitRemaining == waitRemaining));
}


@override
int get hashCode => Object.hash(runtimeType,current,newPassword,confirmation,const DeepCollectionEquality().hash(_touched),status,error,waitRemaining);



}

/// @nodoc
abstract mixin class _$ChangePasswordStateCopyWith<$Res> implements $ChangePasswordStateCopyWith<$Res> {
  factory _$ChangePasswordStateCopyWith(_ChangePasswordState value, $Res Function(_ChangePasswordState) _then) = __$ChangePasswordStateCopyWithImpl;
@override @useResult
$Res call({
 RequiredPasswordInput current, ChangedPasswordInput newPassword, ConfirmedPasswordInput confirmation, Set<ChangePasswordField> touched, FormzSubmissionStatus status, ChangePasswordError? error, Duration? waitRemaining
});




}
/// @nodoc
class __$ChangePasswordStateCopyWithImpl<$Res>
    implements _$ChangePasswordStateCopyWith<$Res> {
  __$ChangePasswordStateCopyWithImpl(this._self, this._then);

  final _ChangePasswordState _self;
  final $Res Function(_ChangePasswordState) _then;

/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = null,Object? newPassword = null,Object? confirmation = null,Object? touched = null,Object? status = null,Object? error = freezed,Object? waitRemaining = freezed,}) {
  return _then(_ChangePasswordState(
current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as RequiredPasswordInput,newPassword: null == newPassword ? _self.newPassword : newPassword // ignore: cast_nullable_to_non_nullable
as ChangedPasswordInput,confirmation: null == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as ConfirmedPasswordInput,touched: null == touched ? _self._touched : touched // ignore: cast_nullable_to_non_nullable
as Set<ChangePasswordField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ChangePasswordError?,waitRemaining: freezed == waitRemaining ? _self.waitRemaining : waitRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}


}

// dart format on
