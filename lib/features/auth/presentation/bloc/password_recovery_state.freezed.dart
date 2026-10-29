// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'password_recovery_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PasswordRecoveryState {

 RecoveryMode get mode; RecoveryStep get step; EmailInput get email; String? get requestedEmail; OtpInput get code; String? get acceptedCode; NewPasswordInput get newPassword; ConfirmedPasswordInput get confirmation; FormzSubmissionStatus get status; RecoveryError? get error; RecoveryNotice? get notice; DateTime? get resendAt; Duration? get resendRemaining; Session? get session; RecoveryExit? get exit; Set<RecoveryField> get touched; bool get emailFixed;
/// Create a copy of PasswordRecoveryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordRecoveryStateCopyWith<PasswordRecoveryState> get copyWith => _$PasswordRecoveryStateCopyWithImpl<PasswordRecoveryState>(this as PasswordRecoveryState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordRecoveryState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.step, step) || other.step == step)&&(identical(other.email, email) || other.email == email)&&(identical(other.requestedEmail, requestedEmail) || other.requestedEmail == requestedEmail)&&(identical(other.code, code) || other.code == code)&&(identical(other.acceptedCode, acceptedCode) || other.acceptedCode == acceptedCode)&&(identical(other.newPassword, newPassword) || other.newPassword == newPassword)&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.resendAt, resendAt) || other.resendAt == resendAt)&&(identical(other.resendRemaining, resendRemaining) || other.resendRemaining == resendRemaining)&&(identical(other.session, session) || other.session == session)&&(identical(other.exit, exit) || other.exit == exit)&&const DeepCollectionEquality().equals(other.touched, touched)&&(identical(other.emailFixed, emailFixed) || other.emailFixed == emailFixed));
}


@override
int get hashCode => Object.hash(runtimeType,mode,step,email,requestedEmail,code,acceptedCode,newPassword,confirmation,status,error,notice,resendAt,resendRemaining,session,exit,const DeepCollectionEquality().hash(touched),emailFixed);



}

/// @nodoc
abstract mixin class $PasswordRecoveryStateCopyWith<$Res>  {
  factory $PasswordRecoveryStateCopyWith(PasswordRecoveryState value, $Res Function(PasswordRecoveryState) _then) = _$PasswordRecoveryStateCopyWithImpl;
@useResult
$Res call({
 RecoveryMode mode, RecoveryStep step, EmailInput email, String? requestedEmail, OtpInput code, String? acceptedCode, NewPasswordInput newPassword, ConfirmedPasswordInput confirmation, FormzSubmissionStatus status, RecoveryError? error, RecoveryNotice? notice, DateTime? resendAt, Duration? resendRemaining, Session? session, RecoveryExit? exit, Set<RecoveryField> touched, bool emailFixed
});




}
/// @nodoc
class _$PasswordRecoveryStateCopyWithImpl<$Res>
    implements $PasswordRecoveryStateCopyWith<$Res> {
  _$PasswordRecoveryStateCopyWithImpl(this._self, this._then);

  final PasswordRecoveryState _self;
  final $Res Function(PasswordRecoveryState) _then;

/// Create a copy of PasswordRecoveryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? step = null,Object? email = null,Object? requestedEmail = freezed,Object? code = null,Object? acceptedCode = freezed,Object? newPassword = null,Object? confirmation = null,Object? status = null,Object? error = freezed,Object? notice = freezed,Object? resendAt = freezed,Object? resendRemaining = freezed,Object? session = freezed,Object? exit = freezed,Object? touched = null,Object? emailFixed = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as RecoveryMode,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as RecoveryStep,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as EmailInput,requestedEmail: freezed == requestedEmail ? _self.requestedEmail : requestedEmail // ignore: cast_nullable_to_non_nullable
as String?,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as OtpInput,acceptedCode: freezed == acceptedCode ? _self.acceptedCode : acceptedCode // ignore: cast_nullable_to_non_nullable
as String?,newPassword: null == newPassword ? _self.newPassword : newPassword // ignore: cast_nullable_to_non_nullable
as NewPasswordInput,confirmation: null == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as ConfirmedPasswordInput,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as RecoveryError?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as RecoveryNotice?,resendAt: freezed == resendAt ? _self.resendAt : resendAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resendRemaining: freezed == resendRemaining ? _self.resendRemaining : resendRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,exit: freezed == exit ? _self.exit : exit // ignore: cast_nullable_to_non_nullable
as RecoveryExit?,touched: null == touched ? _self.touched : touched // ignore: cast_nullable_to_non_nullable
as Set<RecoveryField>,emailFixed: null == emailFixed ? _self.emailFixed : emailFixed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PasswordRecoveryState].
extension PasswordRecoveryStatePatterns on PasswordRecoveryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PasswordRecoveryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PasswordRecoveryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PasswordRecoveryState value)  $default,){
final _that = this;
switch (_that) {
case _PasswordRecoveryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PasswordRecoveryState value)?  $default,){
final _that = this;
switch (_that) {
case _PasswordRecoveryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RecoveryMode mode,  RecoveryStep step,  EmailInput email,  String? requestedEmail,  OtpInput code,  String? acceptedCode,  NewPasswordInput newPassword,  ConfirmedPasswordInput confirmation,  FormzSubmissionStatus status,  RecoveryError? error,  RecoveryNotice? notice,  DateTime? resendAt,  Duration? resendRemaining,  Session? session,  RecoveryExit? exit,  Set<RecoveryField> touched,  bool emailFixed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PasswordRecoveryState() when $default != null:
return $default(_that.mode,_that.step,_that.email,_that.requestedEmail,_that.code,_that.acceptedCode,_that.newPassword,_that.confirmation,_that.status,_that.error,_that.notice,_that.resendAt,_that.resendRemaining,_that.session,_that.exit,_that.touched,_that.emailFixed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RecoveryMode mode,  RecoveryStep step,  EmailInput email,  String? requestedEmail,  OtpInput code,  String? acceptedCode,  NewPasswordInput newPassword,  ConfirmedPasswordInput confirmation,  FormzSubmissionStatus status,  RecoveryError? error,  RecoveryNotice? notice,  DateTime? resendAt,  Duration? resendRemaining,  Session? session,  RecoveryExit? exit,  Set<RecoveryField> touched,  bool emailFixed)  $default,) {final _that = this;
switch (_that) {
case _PasswordRecoveryState():
return $default(_that.mode,_that.step,_that.email,_that.requestedEmail,_that.code,_that.acceptedCode,_that.newPassword,_that.confirmation,_that.status,_that.error,_that.notice,_that.resendAt,_that.resendRemaining,_that.session,_that.exit,_that.touched,_that.emailFixed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RecoveryMode mode,  RecoveryStep step,  EmailInput email,  String? requestedEmail,  OtpInput code,  String? acceptedCode,  NewPasswordInput newPassword,  ConfirmedPasswordInput confirmation,  FormzSubmissionStatus status,  RecoveryError? error,  RecoveryNotice? notice,  DateTime? resendAt,  Duration? resendRemaining,  Session? session,  RecoveryExit? exit,  Set<RecoveryField> touched,  bool emailFixed)?  $default,) {final _that = this;
switch (_that) {
case _PasswordRecoveryState() when $default != null:
return $default(_that.mode,_that.step,_that.email,_that.requestedEmail,_that.code,_that.acceptedCode,_that.newPassword,_that.confirmation,_that.status,_that.error,_that.notice,_that.resendAt,_that.resendRemaining,_that.session,_that.exit,_that.touched,_that.emailFixed);case _:
  return null;

}
}

}

/// @nodoc


class _PasswordRecoveryState extends PasswordRecoveryState {
  const _PasswordRecoveryState({this.mode = RecoveryMode.public, this.step = RecoveryStep.email, this.email = const EmailInput.pure(), this.requestedEmail, this.code = const OtpInput.pure(), this.acceptedCode, this.newPassword = const NewPasswordInput.pure(), this.confirmation = const ConfirmedPasswordInput.pure(), this.status = FormzSubmissionStatus.initial, this.error, this.notice, this.resendAt, this.resendRemaining, this.session, this.exit, final  Set<RecoveryField> touched = const <RecoveryField>{}, this.emailFixed = false}): _touched = touched,super._();
  

@override@JsonKey() final  RecoveryMode mode;
@override@JsonKey() final  RecoveryStep step;
@override@JsonKey() final  EmailInput email;
@override final  String? requestedEmail;
@override@JsonKey() final  OtpInput code;
@override final  String? acceptedCode;
@override@JsonKey() final  NewPasswordInput newPassword;
@override@JsonKey() final  ConfirmedPasswordInput confirmation;
@override@JsonKey() final  FormzSubmissionStatus status;
@override final  RecoveryError? error;
@override final  RecoveryNotice? notice;
@override final  DateTime? resendAt;
@override final  Duration? resendRemaining;
@override final  Session? session;
@override final  RecoveryExit? exit;
 final  Set<RecoveryField> _touched;
@override@JsonKey() Set<RecoveryField> get touched {
  if (_touched is EqualUnmodifiableSetView) return _touched;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_touched);
}

@override@JsonKey() final  bool emailFixed;

/// Create a copy of PasswordRecoveryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasswordRecoveryStateCopyWith<_PasswordRecoveryState> get copyWith => __$PasswordRecoveryStateCopyWithImpl<_PasswordRecoveryState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordRecoveryState&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.step, step) || other.step == step)&&(identical(other.email, email) || other.email == email)&&(identical(other.requestedEmail, requestedEmail) || other.requestedEmail == requestedEmail)&&(identical(other.code, code) || other.code == code)&&(identical(other.acceptedCode, acceptedCode) || other.acceptedCode == acceptedCode)&&(identical(other.newPassword, newPassword) || other.newPassword == newPassword)&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.resendAt, resendAt) || other.resendAt == resendAt)&&(identical(other.resendRemaining, resendRemaining) || other.resendRemaining == resendRemaining)&&(identical(other.session, session) || other.session == session)&&(identical(other.exit, exit) || other.exit == exit)&&const DeepCollectionEquality().equals(other._touched, _touched)&&(identical(other.emailFixed, emailFixed) || other.emailFixed == emailFixed));
}


@override
int get hashCode => Object.hash(runtimeType,mode,step,email,requestedEmail,code,acceptedCode,newPassword,confirmation,status,error,notice,resendAt,resendRemaining,session,exit,const DeepCollectionEquality().hash(_touched),emailFixed);



}

/// @nodoc
abstract mixin class _$PasswordRecoveryStateCopyWith<$Res> implements $PasswordRecoveryStateCopyWith<$Res> {
  factory _$PasswordRecoveryStateCopyWith(_PasswordRecoveryState value, $Res Function(_PasswordRecoveryState) _then) = __$PasswordRecoveryStateCopyWithImpl;
@override @useResult
$Res call({
 RecoveryMode mode, RecoveryStep step, EmailInput email, String? requestedEmail, OtpInput code, String? acceptedCode, NewPasswordInput newPassword, ConfirmedPasswordInput confirmation, FormzSubmissionStatus status, RecoveryError? error, RecoveryNotice? notice, DateTime? resendAt, Duration? resendRemaining, Session? session, RecoveryExit? exit, Set<RecoveryField> touched, bool emailFixed
});




}
/// @nodoc
class __$PasswordRecoveryStateCopyWithImpl<$Res>
    implements _$PasswordRecoveryStateCopyWith<$Res> {
  __$PasswordRecoveryStateCopyWithImpl(this._self, this._then);

  final _PasswordRecoveryState _self;
  final $Res Function(_PasswordRecoveryState) _then;

/// Create a copy of PasswordRecoveryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? step = null,Object? email = null,Object? requestedEmail = freezed,Object? code = null,Object? acceptedCode = freezed,Object? newPassword = null,Object? confirmation = null,Object? status = null,Object? error = freezed,Object? notice = freezed,Object? resendAt = freezed,Object? resendRemaining = freezed,Object? session = freezed,Object? exit = freezed,Object? touched = null,Object? emailFixed = null,}) {
  return _then(_PasswordRecoveryState(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as RecoveryMode,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as RecoveryStep,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as EmailInput,requestedEmail: freezed == requestedEmail ? _self.requestedEmail : requestedEmail // ignore: cast_nullable_to_non_nullable
as String?,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as OtpInput,acceptedCode: freezed == acceptedCode ? _self.acceptedCode : acceptedCode // ignore: cast_nullable_to_non_nullable
as String?,newPassword: null == newPassword ? _self.newPassword : newPassword // ignore: cast_nullable_to_non_nullable
as NewPasswordInput,confirmation: null == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as ConfirmedPasswordInput,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as RecoveryError?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as RecoveryNotice?,resendAt: freezed == resendAt ? _self.resendAt : resendAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resendRemaining: freezed == resendRemaining ? _self.resendRemaining : resendRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,exit: freezed == exit ? _self.exit : exit // ignore: cast_nullable_to_non_nullable
as RecoveryExit?,touched: null == touched ? _self._touched : touched // ignore: cast_nullable_to_non_nullable
as Set<RecoveryField>,emailFixed: null == emailFixed ? _self.emailFixed : emailFixed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
