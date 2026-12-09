// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'complete_account_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CompleteAccountState {

 SocialProvider get provider; NameInput get firstName; NameInput get lastName; EmailInput get email; bool get emailLocked; PhoneInput get phone; CountryOption get country; CountryCatalog? get catalog; Set<CompleteAccountField> get touched; FormzSubmissionStatus get status; Set<CompleteAccountField> get serverFieldErrors; bool get phoneTaken; bool get expired; bool get switching; CompleteAccountError? get generalError; CompleteAccountExit? get exit; Session? get session;
/// Create a copy of CompleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompleteAccountStateCopyWith<CompleteAccountState> get copyWith => _$CompleteAccountStateCopyWithImpl<CompleteAccountState>(this as CompleteAccountState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompleteAccountState&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.emailLocked, emailLocked) || other.emailLocked == emailLocked)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.country, country) || other.country == country)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&const DeepCollectionEquality().equals(other.touched, touched)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.serverFieldErrors, serverFieldErrors)&&(identical(other.phoneTaken, phoneTaken) || other.phoneTaken == phoneTaken)&&(identical(other.expired, expired) || other.expired == expired)&&(identical(other.switching, switching) || other.switching == switching)&&(identical(other.generalError, generalError) || other.generalError == generalError)&&(identical(other.exit, exit) || other.exit == exit)&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode => Object.hash(runtimeType,provider,firstName,lastName,email,emailLocked,phone,country,catalog,const DeepCollectionEquality().hash(touched),status,const DeepCollectionEquality().hash(serverFieldErrors),phoneTaken,expired,switching,generalError,exit,session);



}

/// @nodoc
abstract mixin class $CompleteAccountStateCopyWith<$Res>  {
  factory $CompleteAccountStateCopyWith(CompleteAccountState value, $Res Function(CompleteAccountState) _then) = _$CompleteAccountStateCopyWithImpl;
@useResult
$Res call({
 SocialProvider provider, NameInput firstName, NameInput lastName, EmailInput email, bool emailLocked, PhoneInput phone, CountryOption country, CountryCatalog? catalog, Set<CompleteAccountField> touched, FormzSubmissionStatus status, Set<CompleteAccountField> serverFieldErrors, bool phoneTaken, bool expired, bool switching, CompleteAccountError? generalError, CompleteAccountExit? exit, Session? session
});




}
/// @nodoc
class _$CompleteAccountStateCopyWithImpl<$Res>
    implements $CompleteAccountStateCopyWith<$Res> {
  _$CompleteAccountStateCopyWithImpl(this._self, this._then);

  final CompleteAccountState _self;
  final $Res Function(CompleteAccountState) _then;

/// Create a copy of CompleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? emailLocked = null,Object? phone = null,Object? country = null,Object? catalog = freezed,Object? touched = null,Object? status = null,Object? serverFieldErrors = null,Object? phoneTaken = null,Object? expired = null,Object? switching = null,Object? generalError = freezed,Object? exit = freezed,Object? session = freezed,}) {
  return _then(_self.copyWith(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as NameInput,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as NameInput,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as EmailInput,emailLocked: null == emailLocked ? _self.emailLocked : emailLocked // ignore: cast_nullable_to_non_nullable
as bool,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneInput,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as CountryOption,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,touched: null == touched ? _self.touched : touched // ignore: cast_nullable_to_non_nullable
as Set<CompleteAccountField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,serverFieldErrors: null == serverFieldErrors ? _self.serverFieldErrors : serverFieldErrors // ignore: cast_nullable_to_non_nullable
as Set<CompleteAccountField>,phoneTaken: null == phoneTaken ? _self.phoneTaken : phoneTaken // ignore: cast_nullable_to_non_nullable
as bool,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,switching: null == switching ? _self.switching : switching // ignore: cast_nullable_to_non_nullable
as bool,generalError: freezed == generalError ? _self.generalError : generalError // ignore: cast_nullable_to_non_nullable
as CompleteAccountError?,exit: freezed == exit ? _self.exit : exit // ignore: cast_nullable_to_non_nullable
as CompleteAccountExit?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,
  ));
}

}


/// Adds pattern-matching-related methods to [CompleteAccountState].
extension CompleteAccountStatePatterns on CompleteAccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompleteAccountState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompleteAccountState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompleteAccountState value)  $default,){
final _that = this;
switch (_that) {
case _CompleteAccountState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompleteAccountState value)?  $default,){
final _that = this;
switch (_that) {
case _CompleteAccountState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SocialProvider provider,  NameInput firstName,  NameInput lastName,  EmailInput email,  bool emailLocked,  PhoneInput phone,  CountryOption country,  CountryCatalog? catalog,  Set<CompleteAccountField> touched,  FormzSubmissionStatus status,  Set<CompleteAccountField> serverFieldErrors,  bool phoneTaken,  bool expired,  bool switching,  CompleteAccountError? generalError,  CompleteAccountExit? exit,  Session? session)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompleteAccountState() when $default != null:
return $default(_that.provider,_that.firstName,_that.lastName,_that.email,_that.emailLocked,_that.phone,_that.country,_that.catalog,_that.touched,_that.status,_that.serverFieldErrors,_that.phoneTaken,_that.expired,_that.switching,_that.generalError,_that.exit,_that.session);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SocialProvider provider,  NameInput firstName,  NameInput lastName,  EmailInput email,  bool emailLocked,  PhoneInput phone,  CountryOption country,  CountryCatalog? catalog,  Set<CompleteAccountField> touched,  FormzSubmissionStatus status,  Set<CompleteAccountField> serverFieldErrors,  bool phoneTaken,  bool expired,  bool switching,  CompleteAccountError? generalError,  CompleteAccountExit? exit,  Session? session)  $default,) {final _that = this;
switch (_that) {
case _CompleteAccountState():
return $default(_that.provider,_that.firstName,_that.lastName,_that.email,_that.emailLocked,_that.phone,_that.country,_that.catalog,_that.touched,_that.status,_that.serverFieldErrors,_that.phoneTaken,_that.expired,_that.switching,_that.generalError,_that.exit,_that.session);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SocialProvider provider,  NameInput firstName,  NameInput lastName,  EmailInput email,  bool emailLocked,  PhoneInput phone,  CountryOption country,  CountryCatalog? catalog,  Set<CompleteAccountField> touched,  FormzSubmissionStatus status,  Set<CompleteAccountField> serverFieldErrors,  bool phoneTaken,  bool expired,  bool switching,  CompleteAccountError? generalError,  CompleteAccountExit? exit,  Session? session)?  $default,) {final _that = this;
switch (_that) {
case _CompleteAccountState() when $default != null:
return $default(_that.provider,_that.firstName,_that.lastName,_that.email,_that.emailLocked,_that.phone,_that.country,_that.catalog,_that.touched,_that.status,_that.serverFieldErrors,_that.phoneTaken,_that.expired,_that.switching,_that.generalError,_that.exit,_that.session);case _:
  return null;

}
}

}

/// @nodoc


class _CompleteAccountState extends CompleteAccountState {
  const _CompleteAccountState({this.provider = SocialProvider.google, this.firstName = const NameInput.pure(), this.lastName = const NameInput.pure(), this.email = const EmailInput.pure(), this.emailLocked = false, this.phone = const PhoneInput.pure(), this.country = defaultSignUpCountry, this.catalog, final  Set<CompleteAccountField> touched = const <CompleteAccountField>{}, this.status = FormzSubmissionStatus.initial, final  Set<CompleteAccountField> serverFieldErrors = const <CompleteAccountField>{}, this.phoneTaken = false, this.expired = false, this.switching = false, this.generalError, this.exit, this.session}): _touched = touched,_serverFieldErrors = serverFieldErrors,super._();
  

@override@JsonKey() final  SocialProvider provider;
@override@JsonKey() final  NameInput firstName;
@override@JsonKey() final  NameInput lastName;
@override@JsonKey() final  EmailInput email;
@override@JsonKey() final  bool emailLocked;
@override@JsonKey() final  PhoneInput phone;
@override@JsonKey() final  CountryOption country;
@override final  CountryCatalog? catalog;
 final  Set<CompleteAccountField> _touched;
@override@JsonKey() Set<CompleteAccountField> get touched {
  if (_touched is EqualUnmodifiableSetView) return _touched;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_touched);
}

@override@JsonKey() final  FormzSubmissionStatus status;
 final  Set<CompleteAccountField> _serverFieldErrors;
@override@JsonKey() Set<CompleteAccountField> get serverFieldErrors {
  if (_serverFieldErrors is EqualUnmodifiableSetView) return _serverFieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_serverFieldErrors);
}

@override@JsonKey() final  bool phoneTaken;
@override@JsonKey() final  bool expired;
@override@JsonKey() final  bool switching;
@override final  CompleteAccountError? generalError;
@override final  CompleteAccountExit? exit;
@override final  Session? session;

/// Create a copy of CompleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompleteAccountStateCopyWith<_CompleteAccountState> get copyWith => __$CompleteAccountStateCopyWithImpl<_CompleteAccountState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompleteAccountState&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.emailLocked, emailLocked) || other.emailLocked == emailLocked)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.country, country) || other.country == country)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&const DeepCollectionEquality().equals(other._touched, _touched)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._serverFieldErrors, _serverFieldErrors)&&(identical(other.phoneTaken, phoneTaken) || other.phoneTaken == phoneTaken)&&(identical(other.expired, expired) || other.expired == expired)&&(identical(other.switching, switching) || other.switching == switching)&&(identical(other.generalError, generalError) || other.generalError == generalError)&&(identical(other.exit, exit) || other.exit == exit)&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode => Object.hash(runtimeType,provider,firstName,lastName,email,emailLocked,phone,country,catalog,const DeepCollectionEquality().hash(_touched),status,const DeepCollectionEquality().hash(_serverFieldErrors),phoneTaken,expired,switching,generalError,exit,session);



}

/// @nodoc
abstract mixin class _$CompleteAccountStateCopyWith<$Res> implements $CompleteAccountStateCopyWith<$Res> {
  factory _$CompleteAccountStateCopyWith(_CompleteAccountState value, $Res Function(_CompleteAccountState) _then) = __$CompleteAccountStateCopyWithImpl;
@override @useResult
$Res call({
 SocialProvider provider, NameInput firstName, NameInput lastName, EmailInput email, bool emailLocked, PhoneInput phone, CountryOption country, CountryCatalog? catalog, Set<CompleteAccountField> touched, FormzSubmissionStatus status, Set<CompleteAccountField> serverFieldErrors, bool phoneTaken, bool expired, bool switching, CompleteAccountError? generalError, CompleteAccountExit? exit, Session? session
});




}
/// @nodoc
class __$CompleteAccountStateCopyWithImpl<$Res>
    implements _$CompleteAccountStateCopyWith<$Res> {
  __$CompleteAccountStateCopyWithImpl(this._self, this._then);

  final _CompleteAccountState _self;
  final $Res Function(_CompleteAccountState) _then;

/// Create a copy of CompleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? emailLocked = null,Object? phone = null,Object? country = null,Object? catalog = freezed,Object? touched = null,Object? status = null,Object? serverFieldErrors = null,Object? phoneTaken = null,Object? expired = null,Object? switching = null,Object? generalError = freezed,Object? exit = freezed,Object? session = freezed,}) {
  return _then(_CompleteAccountState(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as NameInput,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as NameInput,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as EmailInput,emailLocked: null == emailLocked ? _self.emailLocked : emailLocked // ignore: cast_nullable_to_non_nullable
as bool,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneInput,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as CountryOption,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,touched: null == touched ? _self._touched : touched // ignore: cast_nullable_to_non_nullable
as Set<CompleteAccountField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,serverFieldErrors: null == serverFieldErrors ? _self._serverFieldErrors : serverFieldErrors // ignore: cast_nullable_to_non_nullable
as Set<CompleteAccountField>,phoneTaken: null == phoneTaken ? _self.phoneTaken : phoneTaken // ignore: cast_nullable_to_non_nullable
as bool,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,switching: null == switching ? _self.switching : switching // ignore: cast_nullable_to_non_nullable
as bool,generalError: freezed == generalError ? _self.generalError : generalError // ignore: cast_nullable_to_non_nullable
as CompleteAccountError?,exit: freezed == exit ? _self.exit : exit // ignore: cast_nullable_to_non_nullable
as CompleteAccountExit?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,
  ));
}


}

// dart format on
