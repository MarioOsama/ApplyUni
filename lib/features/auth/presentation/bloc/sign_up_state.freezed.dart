// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sign_up_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SignUpState {

 NameInput get firstName; NameInput get lastName; EmailInput get email; PhoneInput get phone; NewPasswordInput get password; Set<SignUpField> get touched; FormzSubmissionStatus get status; Set<SignUpField> get serverFieldErrors; SignUpError? get generalError; bool get emailTaken; CountryOption get country; CountryCatalog? get catalog; Session? get session; String? get createdEmail;
/// Create a copy of SignUpState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignUpStateCopyWith<SignUpState> get copyWith => _$SignUpStateCopyWithImpl<SignUpState>(this as SignUpState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignUpState&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.password, password) || other.password == password)&&const DeepCollectionEquality().equals(other.touched, touched)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.serverFieldErrors, serverFieldErrors)&&(identical(other.generalError, generalError) || other.generalError == generalError)&&(identical(other.emailTaken, emailTaken) || other.emailTaken == emailTaken)&&(identical(other.country, country) || other.country == country)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&(identical(other.session, session) || other.session == session)&&(identical(other.createdEmail, createdEmail) || other.createdEmail == createdEmail));
}


@override
int get hashCode => Object.hash(runtimeType,firstName,lastName,email,phone,password,const DeepCollectionEquality().hash(touched),status,const DeepCollectionEquality().hash(serverFieldErrors),generalError,emailTaken,country,catalog,session,createdEmail);



}

/// @nodoc
abstract mixin class $SignUpStateCopyWith<$Res>  {
  factory $SignUpStateCopyWith(SignUpState value, $Res Function(SignUpState) _then) = _$SignUpStateCopyWithImpl;
@useResult
$Res call({
 NameInput firstName, NameInput lastName, EmailInput email, PhoneInput phone, NewPasswordInput password, Set<SignUpField> touched, FormzSubmissionStatus status, Set<SignUpField> serverFieldErrors, SignUpError? generalError, bool emailTaken, CountryOption country, CountryCatalog? catalog, Session? session, String? createdEmail
});




}
/// @nodoc
class _$SignUpStateCopyWithImpl<$Res>
    implements $SignUpStateCopyWith<$Res> {
  _$SignUpStateCopyWithImpl(this._self, this._then);

  final SignUpState _self;
  final $Res Function(SignUpState) _then;

/// Create a copy of SignUpState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = null,Object? password = null,Object? touched = null,Object? status = null,Object? serverFieldErrors = null,Object? generalError = freezed,Object? emailTaken = null,Object? country = null,Object? catalog = freezed,Object? session = freezed,Object? createdEmail = freezed,}) {
  return _then(_self.copyWith(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as NameInput,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as NameInput,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as EmailInput,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneInput,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as NewPasswordInput,touched: null == touched ? _self.touched : touched // ignore: cast_nullable_to_non_nullable
as Set<SignUpField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,serverFieldErrors: null == serverFieldErrors ? _self.serverFieldErrors : serverFieldErrors // ignore: cast_nullable_to_non_nullable
as Set<SignUpField>,generalError: freezed == generalError ? _self.generalError : generalError // ignore: cast_nullable_to_non_nullable
as SignUpError?,emailTaken: null == emailTaken ? _self.emailTaken : emailTaken // ignore: cast_nullable_to_non_nullable
as bool,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as CountryOption,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,createdEmail: freezed == createdEmail ? _self.createdEmail : createdEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SignUpState].
extension SignUpStatePatterns on SignUpState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SignUpState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SignUpState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SignUpState value)  $default,){
final _that = this;
switch (_that) {
case _SignUpState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SignUpState value)?  $default,){
final _that = this;
switch (_that) {
case _SignUpState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NameInput firstName,  NameInput lastName,  EmailInput email,  PhoneInput phone,  NewPasswordInput password,  Set<SignUpField> touched,  FormzSubmissionStatus status,  Set<SignUpField> serverFieldErrors,  SignUpError? generalError,  bool emailTaken,  CountryOption country,  CountryCatalog? catalog,  Session? session,  String? createdEmail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SignUpState() when $default != null:
return $default(_that.firstName,_that.lastName,_that.email,_that.phone,_that.password,_that.touched,_that.status,_that.serverFieldErrors,_that.generalError,_that.emailTaken,_that.country,_that.catalog,_that.session,_that.createdEmail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NameInput firstName,  NameInput lastName,  EmailInput email,  PhoneInput phone,  NewPasswordInput password,  Set<SignUpField> touched,  FormzSubmissionStatus status,  Set<SignUpField> serverFieldErrors,  SignUpError? generalError,  bool emailTaken,  CountryOption country,  CountryCatalog? catalog,  Session? session,  String? createdEmail)  $default,) {final _that = this;
switch (_that) {
case _SignUpState():
return $default(_that.firstName,_that.lastName,_that.email,_that.phone,_that.password,_that.touched,_that.status,_that.serverFieldErrors,_that.generalError,_that.emailTaken,_that.country,_that.catalog,_that.session,_that.createdEmail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NameInput firstName,  NameInput lastName,  EmailInput email,  PhoneInput phone,  NewPasswordInput password,  Set<SignUpField> touched,  FormzSubmissionStatus status,  Set<SignUpField> serverFieldErrors,  SignUpError? generalError,  bool emailTaken,  CountryOption country,  CountryCatalog? catalog,  Session? session,  String? createdEmail)?  $default,) {final _that = this;
switch (_that) {
case _SignUpState() when $default != null:
return $default(_that.firstName,_that.lastName,_that.email,_that.phone,_that.password,_that.touched,_that.status,_that.serverFieldErrors,_that.generalError,_that.emailTaken,_that.country,_that.catalog,_that.session,_that.createdEmail);case _:
  return null;

}
}

}

/// @nodoc


class _SignUpState extends SignUpState {
  const _SignUpState({this.firstName = const NameInput.pure(), this.lastName = const NameInput.pure(), this.email = const EmailInput.pure(), this.phone = const PhoneInput.pure(), this.password = const NewPasswordInput.pure(), final  Set<SignUpField> touched = const <SignUpField>{}, this.status = FormzSubmissionStatus.initial, final  Set<SignUpField> serverFieldErrors = const <SignUpField>{}, this.generalError, this.emailTaken = false, this.country = defaultSignUpCountry, this.catalog, this.session, this.createdEmail}): _touched = touched,_serverFieldErrors = serverFieldErrors,super._();
  

@override@JsonKey() final  NameInput firstName;
@override@JsonKey() final  NameInput lastName;
@override@JsonKey() final  EmailInput email;
@override@JsonKey() final  PhoneInput phone;
@override@JsonKey() final  NewPasswordInput password;
 final  Set<SignUpField> _touched;
@override@JsonKey() Set<SignUpField> get touched {
  if (_touched is EqualUnmodifiableSetView) return _touched;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_touched);
}

@override@JsonKey() final  FormzSubmissionStatus status;
 final  Set<SignUpField> _serverFieldErrors;
@override@JsonKey() Set<SignUpField> get serverFieldErrors {
  if (_serverFieldErrors is EqualUnmodifiableSetView) return _serverFieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_serverFieldErrors);
}

@override final  SignUpError? generalError;
@override@JsonKey() final  bool emailTaken;
@override@JsonKey() final  CountryOption country;
@override final  CountryCatalog? catalog;
@override final  Session? session;
@override final  String? createdEmail;

/// Create a copy of SignUpState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignUpStateCopyWith<_SignUpState> get copyWith => __$SignUpStateCopyWithImpl<_SignUpState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignUpState&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.password, password) || other.password == password)&&const DeepCollectionEquality().equals(other._touched, _touched)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._serverFieldErrors, _serverFieldErrors)&&(identical(other.generalError, generalError) || other.generalError == generalError)&&(identical(other.emailTaken, emailTaken) || other.emailTaken == emailTaken)&&(identical(other.country, country) || other.country == country)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&(identical(other.session, session) || other.session == session)&&(identical(other.createdEmail, createdEmail) || other.createdEmail == createdEmail));
}


@override
int get hashCode => Object.hash(runtimeType,firstName,lastName,email,phone,password,const DeepCollectionEquality().hash(_touched),status,const DeepCollectionEquality().hash(_serverFieldErrors),generalError,emailTaken,country,catalog,session,createdEmail);



}

/// @nodoc
abstract mixin class _$SignUpStateCopyWith<$Res> implements $SignUpStateCopyWith<$Res> {
  factory _$SignUpStateCopyWith(_SignUpState value, $Res Function(_SignUpState) _then) = __$SignUpStateCopyWithImpl;
@override @useResult
$Res call({
 NameInput firstName, NameInput lastName, EmailInput email, PhoneInput phone, NewPasswordInput password, Set<SignUpField> touched, FormzSubmissionStatus status, Set<SignUpField> serverFieldErrors, SignUpError? generalError, bool emailTaken, CountryOption country, CountryCatalog? catalog, Session? session, String? createdEmail
});




}
/// @nodoc
class __$SignUpStateCopyWithImpl<$Res>
    implements _$SignUpStateCopyWith<$Res> {
  __$SignUpStateCopyWithImpl(this._self, this._then);

  final _SignUpState _self;
  final $Res Function(_SignUpState) _then;

/// Create a copy of SignUpState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = null,Object? password = null,Object? touched = null,Object? status = null,Object? serverFieldErrors = null,Object? generalError = freezed,Object? emailTaken = null,Object? country = null,Object? catalog = freezed,Object? session = freezed,Object? createdEmail = freezed,}) {
  return _then(_SignUpState(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as NameInput,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as NameInput,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as EmailInput,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneInput,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as NewPasswordInput,touched: null == touched ? _self._touched : touched // ignore: cast_nullable_to_non_nullable
as Set<SignUpField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,serverFieldErrors: null == serverFieldErrors ? _self._serverFieldErrors : serverFieldErrors // ignore: cast_nullable_to_non_nullable
as Set<SignUpField>,generalError: freezed == generalError ? _self.generalError : generalError // ignore: cast_nullable_to_non_nullable
as SignUpError?,emailTaken: null == emailTaken ? _self.emailTaken : emailTaken // ignore: cast_nullable_to_non_nullable
as bool,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as CountryOption,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,createdEmail: freezed == createdEmail ? _self.createdEmail : createdEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
