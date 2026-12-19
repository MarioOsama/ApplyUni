// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_account_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeleteAccountState {

 DeleteAccountMode? get mode;// The provider to sign in with: Apple in AD.5b, the account's in AD.5.
 SocialProvider? get provider; RequiredPasswordInput get password; bool get passwordTouched;// AD.5b: the password is typed and Apple's sheet is next.
 bool get appleStep; FormzSubmissionStatus get status; DeleteAccountError? get error; Duration? get waitRemaining;
/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountStateCopyWith<DeleteAccountState> get copyWith => _$DeleteAccountStateCopyWithImpl<DeleteAccountState>(this as DeleteAccountState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.password, password) || other.password == password)&&(identical(other.passwordTouched, passwordTouched) || other.passwordTouched == passwordTouched)&&(identical(other.appleStep, appleStep) || other.appleStep == appleStep)&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.waitRemaining, waitRemaining) || other.waitRemaining == waitRemaining));
}


@override
int get hashCode => Object.hash(runtimeType,mode,provider,password,passwordTouched,appleStep,status,error,waitRemaining);



}

/// @nodoc
abstract mixin class $DeleteAccountStateCopyWith<$Res>  {
  factory $DeleteAccountStateCopyWith(DeleteAccountState value, $Res Function(DeleteAccountState) _then) = _$DeleteAccountStateCopyWithImpl;
@useResult
$Res call({
 DeleteAccountMode? mode, SocialProvider? provider, RequiredPasswordInput password, bool passwordTouched, bool appleStep, FormzSubmissionStatus status, DeleteAccountError? error, Duration? waitRemaining
});




}
/// @nodoc
class _$DeleteAccountStateCopyWithImpl<$Res>
    implements $DeleteAccountStateCopyWith<$Res> {
  _$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final DeleteAccountState _self;
  final $Res Function(DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = freezed,Object? provider = freezed,Object? password = null,Object? passwordTouched = null,Object? appleStep = null,Object? status = null,Object? error = freezed,Object? waitRemaining = freezed,}) {
  return _then(_self.copyWith(
mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeleteAccountMode?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider?,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as RequiredPasswordInput,passwordTouched: null == passwordTouched ? _self.passwordTouched : passwordTouched // ignore: cast_nullable_to_non_nullable
as bool,appleStep: null == appleStep ? _self.appleStep : appleStep // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as DeleteAccountError?,waitRemaining: freezed == waitRemaining ? _self.waitRemaining : waitRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeleteAccountState].
extension DeleteAccountStatePatterns on DeleteAccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeleteAccountState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeleteAccountState value)  $default,){
final _that = this;
switch (_that) {
case _DeleteAccountState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeleteAccountState value)?  $default,){
final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DeleteAccountMode? mode,  SocialProvider? provider,  RequiredPasswordInput password,  bool passwordTouched,  bool appleStep,  FormzSubmissionStatus status,  DeleteAccountError? error,  Duration? waitRemaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
return $default(_that.mode,_that.provider,_that.password,_that.passwordTouched,_that.appleStep,_that.status,_that.error,_that.waitRemaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DeleteAccountMode? mode,  SocialProvider? provider,  RequiredPasswordInput password,  bool passwordTouched,  bool appleStep,  FormzSubmissionStatus status,  DeleteAccountError? error,  Duration? waitRemaining)  $default,) {final _that = this;
switch (_that) {
case _DeleteAccountState():
return $default(_that.mode,_that.provider,_that.password,_that.passwordTouched,_that.appleStep,_that.status,_that.error,_that.waitRemaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DeleteAccountMode? mode,  SocialProvider? provider,  RequiredPasswordInput password,  bool passwordTouched,  bool appleStep,  FormzSubmissionStatus status,  DeleteAccountError? error,  Duration? waitRemaining)?  $default,) {final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
return $default(_that.mode,_that.provider,_that.password,_that.passwordTouched,_that.appleStep,_that.status,_that.error,_that.waitRemaining);case _:
  return null;

}
}

}

/// @nodoc


class _DeleteAccountState extends DeleteAccountState {
  const _DeleteAccountState({this.mode, this.provider, this.password = const RequiredPasswordInput.pure(), this.passwordTouched = false, this.appleStep = false, this.status = FormzSubmissionStatus.initial, this.error, this.waitRemaining}): super._();
  

@override final  DeleteAccountMode? mode;
// The provider to sign in with: Apple in AD.5b, the account's in AD.5.
@override final  SocialProvider? provider;
@override@JsonKey() final  RequiredPasswordInput password;
@override@JsonKey() final  bool passwordTouched;
// AD.5b: the password is typed and Apple's sheet is next.
@override@JsonKey() final  bool appleStep;
@override@JsonKey() final  FormzSubmissionStatus status;
@override final  DeleteAccountError? error;
@override final  Duration? waitRemaining;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeleteAccountStateCopyWith<_DeleteAccountState> get copyWith => __$DeleteAccountStateCopyWithImpl<_DeleteAccountState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeleteAccountState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.password, password) || other.password == password)&&(identical(other.passwordTouched, passwordTouched) || other.passwordTouched == passwordTouched)&&(identical(other.appleStep, appleStep) || other.appleStep == appleStep)&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.waitRemaining, waitRemaining) || other.waitRemaining == waitRemaining));
}


@override
int get hashCode => Object.hash(runtimeType,mode,provider,password,passwordTouched,appleStep,status,error,waitRemaining);



}

/// @nodoc
abstract mixin class _$DeleteAccountStateCopyWith<$Res> implements $DeleteAccountStateCopyWith<$Res> {
  factory _$DeleteAccountStateCopyWith(_DeleteAccountState value, $Res Function(_DeleteAccountState) _then) = __$DeleteAccountStateCopyWithImpl;
@override @useResult
$Res call({
 DeleteAccountMode? mode, SocialProvider? provider, RequiredPasswordInput password, bool passwordTouched, bool appleStep, FormzSubmissionStatus status, DeleteAccountError? error, Duration? waitRemaining
});




}
/// @nodoc
class __$DeleteAccountStateCopyWithImpl<$Res>
    implements _$DeleteAccountStateCopyWith<$Res> {
  __$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final _DeleteAccountState _self;
  final $Res Function(_DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = freezed,Object? provider = freezed,Object? password = null,Object? passwordTouched = null,Object? appleStep = null,Object? status = null,Object? error = freezed,Object? waitRemaining = freezed,}) {
  return _then(_DeleteAccountState(
mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeleteAccountMode?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider?,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as RequiredPasswordInput,passwordTouched: null == passwordTouched ? _self.passwordTouched : passwordTouched // ignore: cast_nullable_to_non_nullable
as bool,appleStep: null == appleStep ? _self.appleStep : appleStep // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as DeleteAccountError?,waitRemaining: freezed == waitRemaining ? _self.waitRemaining : waitRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}


}

// dart format on
