// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link_account_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LinkAccountState {

 SocialProvider get provider; EmailInput get email; bool get emailLocked; RequiredPasswordInput get password; Set<LinkField> get touched; FormzSubmissionStatus get status; bool get wrongPassword; LinkError? get error; Duration? get waitRemaining; bool get expired; bool get switching; LinkExit? get exit; Session? get session;
/// Create a copy of LinkAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkAccountStateCopyWith<LinkAccountState> get copyWith => _$LinkAccountStateCopyWithImpl<LinkAccountState>(this as LinkAccountState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkAccountState&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.email, email) || other.email == email)&&(identical(other.emailLocked, emailLocked) || other.emailLocked == emailLocked)&&(identical(other.password, password) || other.password == password)&&const DeepCollectionEquality().equals(other.touched, touched)&&(identical(other.status, status) || other.status == status)&&(identical(other.wrongPassword, wrongPassword) || other.wrongPassword == wrongPassword)&&(identical(other.error, error) || other.error == error)&&(identical(other.waitRemaining, waitRemaining) || other.waitRemaining == waitRemaining)&&(identical(other.expired, expired) || other.expired == expired)&&(identical(other.switching, switching) || other.switching == switching)&&(identical(other.exit, exit) || other.exit == exit)&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode => Object.hash(runtimeType,provider,email,emailLocked,password,const DeepCollectionEquality().hash(touched),status,wrongPassword,error,waitRemaining,expired,switching,exit,session);



}

/// @nodoc
abstract mixin class $LinkAccountStateCopyWith<$Res>  {
  factory $LinkAccountStateCopyWith(LinkAccountState value, $Res Function(LinkAccountState) _then) = _$LinkAccountStateCopyWithImpl;
@useResult
$Res call({
 SocialProvider provider, EmailInput email, bool emailLocked, RequiredPasswordInput password, Set<LinkField> touched, FormzSubmissionStatus status, bool wrongPassword, LinkError? error, Duration? waitRemaining, bool expired, bool switching, LinkExit? exit, Session? session
});




}
/// @nodoc
class _$LinkAccountStateCopyWithImpl<$Res>
    implements $LinkAccountStateCopyWith<$Res> {
  _$LinkAccountStateCopyWithImpl(this._self, this._then);

  final LinkAccountState _self;
  final $Res Function(LinkAccountState) _then;

/// Create a copy of LinkAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? email = null,Object? emailLocked = null,Object? password = null,Object? touched = null,Object? status = null,Object? wrongPassword = null,Object? error = freezed,Object? waitRemaining = freezed,Object? expired = null,Object? switching = null,Object? exit = freezed,Object? session = freezed,}) {
  return _then(_self.copyWith(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as EmailInput,emailLocked: null == emailLocked ? _self.emailLocked : emailLocked // ignore: cast_nullable_to_non_nullable
as bool,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as RequiredPasswordInput,touched: null == touched ? _self.touched : touched // ignore: cast_nullable_to_non_nullable
as Set<LinkField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,wrongPassword: null == wrongPassword ? _self.wrongPassword : wrongPassword // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as LinkError?,waitRemaining: freezed == waitRemaining ? _self.waitRemaining : waitRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,switching: null == switching ? _self.switching : switching // ignore: cast_nullable_to_non_nullable
as bool,exit: freezed == exit ? _self.exit : exit // ignore: cast_nullable_to_non_nullable
as LinkExit?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkAccountState].
extension LinkAccountStatePatterns on LinkAccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkAccountState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkAccountState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkAccountState value)  $default,){
final _that = this;
switch (_that) {
case _LinkAccountState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkAccountState value)?  $default,){
final _that = this;
switch (_that) {
case _LinkAccountState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SocialProvider provider,  EmailInput email,  bool emailLocked,  RequiredPasswordInput password,  Set<LinkField> touched,  FormzSubmissionStatus status,  bool wrongPassword,  LinkError? error,  Duration? waitRemaining,  bool expired,  bool switching,  LinkExit? exit,  Session? session)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkAccountState() when $default != null:
return $default(_that.provider,_that.email,_that.emailLocked,_that.password,_that.touched,_that.status,_that.wrongPassword,_that.error,_that.waitRemaining,_that.expired,_that.switching,_that.exit,_that.session);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SocialProvider provider,  EmailInput email,  bool emailLocked,  RequiredPasswordInput password,  Set<LinkField> touched,  FormzSubmissionStatus status,  bool wrongPassword,  LinkError? error,  Duration? waitRemaining,  bool expired,  bool switching,  LinkExit? exit,  Session? session)  $default,) {final _that = this;
switch (_that) {
case _LinkAccountState():
return $default(_that.provider,_that.email,_that.emailLocked,_that.password,_that.touched,_that.status,_that.wrongPassword,_that.error,_that.waitRemaining,_that.expired,_that.switching,_that.exit,_that.session);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SocialProvider provider,  EmailInput email,  bool emailLocked,  RequiredPasswordInput password,  Set<LinkField> touched,  FormzSubmissionStatus status,  bool wrongPassword,  LinkError? error,  Duration? waitRemaining,  bool expired,  bool switching,  LinkExit? exit,  Session? session)?  $default,) {final _that = this;
switch (_that) {
case _LinkAccountState() when $default != null:
return $default(_that.provider,_that.email,_that.emailLocked,_that.password,_that.touched,_that.status,_that.wrongPassword,_that.error,_that.waitRemaining,_that.expired,_that.switching,_that.exit,_that.session);case _:
  return null;

}
}

}

/// @nodoc


class _LinkAccountState extends LinkAccountState {
  const _LinkAccountState({this.provider = SocialProvider.google, this.email = const EmailInput.pure(), this.emailLocked = true, this.password = const RequiredPasswordInput.pure(), final  Set<LinkField> touched = const <LinkField>{}, this.status = FormzSubmissionStatus.initial, this.wrongPassword = false, this.error, this.waitRemaining, this.expired = false, this.switching = false, this.exit, this.session}): _touched = touched,super._();
  

@override@JsonKey() final  SocialProvider provider;
@override@JsonKey() final  EmailInput email;
@override@JsonKey() final  bool emailLocked;
@override@JsonKey() final  RequiredPasswordInput password;
 final  Set<LinkField> _touched;
@override@JsonKey() Set<LinkField> get touched {
  if (_touched is EqualUnmodifiableSetView) return _touched;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_touched);
}

@override@JsonKey() final  FormzSubmissionStatus status;
@override@JsonKey() final  bool wrongPassword;
@override final  LinkError? error;
@override final  Duration? waitRemaining;
@override@JsonKey() final  bool expired;
@override@JsonKey() final  bool switching;
@override final  LinkExit? exit;
@override final  Session? session;

/// Create a copy of LinkAccountState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkAccountStateCopyWith<_LinkAccountState> get copyWith => __$LinkAccountStateCopyWithImpl<_LinkAccountState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkAccountState&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.email, email) || other.email == email)&&(identical(other.emailLocked, emailLocked) || other.emailLocked == emailLocked)&&(identical(other.password, password) || other.password == password)&&const DeepCollectionEquality().equals(other._touched, _touched)&&(identical(other.status, status) || other.status == status)&&(identical(other.wrongPassword, wrongPassword) || other.wrongPassword == wrongPassword)&&(identical(other.error, error) || other.error == error)&&(identical(other.waitRemaining, waitRemaining) || other.waitRemaining == waitRemaining)&&(identical(other.expired, expired) || other.expired == expired)&&(identical(other.switching, switching) || other.switching == switching)&&(identical(other.exit, exit) || other.exit == exit)&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode => Object.hash(runtimeType,provider,email,emailLocked,password,const DeepCollectionEquality().hash(_touched),status,wrongPassword,error,waitRemaining,expired,switching,exit,session);



}

/// @nodoc
abstract mixin class _$LinkAccountStateCopyWith<$Res> implements $LinkAccountStateCopyWith<$Res> {
  factory _$LinkAccountStateCopyWith(_LinkAccountState value, $Res Function(_LinkAccountState) _then) = __$LinkAccountStateCopyWithImpl;
@override @useResult
$Res call({
 SocialProvider provider, EmailInput email, bool emailLocked, RequiredPasswordInput password, Set<LinkField> touched, FormzSubmissionStatus status, bool wrongPassword, LinkError? error, Duration? waitRemaining, bool expired, bool switching, LinkExit? exit, Session? session
});




}
/// @nodoc
class __$LinkAccountStateCopyWithImpl<$Res>
    implements _$LinkAccountStateCopyWith<$Res> {
  __$LinkAccountStateCopyWithImpl(this._self, this._then);

  final _LinkAccountState _self;
  final $Res Function(_LinkAccountState) _then;

/// Create a copy of LinkAccountState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? email = null,Object? emailLocked = null,Object? password = null,Object? touched = null,Object? status = null,Object? wrongPassword = null,Object? error = freezed,Object? waitRemaining = freezed,Object? expired = null,Object? switching = null,Object? exit = freezed,Object? session = freezed,}) {
  return _then(_LinkAccountState(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as EmailInput,emailLocked: null == emailLocked ? _self.emailLocked : emailLocked // ignore: cast_nullable_to_non_nullable
as bool,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as RequiredPasswordInput,touched: null == touched ? _self._touched : touched // ignore: cast_nullable_to_non_nullable
as Set<LinkField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,wrongPassword: null == wrongPassword ? _self.wrongPassword : wrongPassword // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as LinkError?,waitRemaining: freezed == waitRemaining ? _self.waitRemaining : waitRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,switching: null == switching ? _self.switching : switching // ignore: cast_nullable_to_non_nullable
as bool,exit: freezed == exit ? _self.exit : exit // ignore: cast_nullable_to_non_nullable
as LinkExit?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,
  ));
}


}

// dart format on
