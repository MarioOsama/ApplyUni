// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthState);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $AuthStateCopyWith<$Res>  {
$AuthStateCopyWith(AuthState _, $Res Function(AuthState) __);
}


/// Adds pattern-matching-related methods to [AuthState].
extension AuthStatePatterns on AuthState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Unauthenticated value)?  unauthenticated,TResult Function( Guest value)?  guest,TResult Function( Authenticated value)?  authenticated,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Unauthenticated() when unauthenticated != null:
return unauthenticated(_that);case Guest() when guest != null:
return guest(_that);case Authenticated() when authenticated != null:
return authenticated(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Unauthenticated value)  unauthenticated,required TResult Function( Guest value)  guest,required TResult Function( Authenticated value)  authenticated,}){
final _that = this;
switch (_that) {
case Unauthenticated():
return unauthenticated(_that);case Guest():
return guest(_that);case Authenticated():
return authenticated(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Unauthenticated value)?  unauthenticated,TResult? Function( Guest value)?  guest,TResult? Function( Authenticated value)?  authenticated,}){
final _that = this;
switch (_that) {
case Unauthenticated() when unauthenticated != null:
return unauthenticated(_that);case Guest() when guest != null:
return guest(_that);case Authenticated() when authenticated != null:
return authenticated(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( UnauthReason reason,  String? prefillEmail)?  unauthenticated,TResult Function()?  guest,TResult Function( Student student,  bool isNewAccount,  bool returnAllowed)?  authenticated,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Unauthenticated() when unauthenticated != null:
return unauthenticated(_that.reason,_that.prefillEmail);case Guest() when guest != null:
return guest();case Authenticated() when authenticated != null:
return authenticated(_that.student,_that.isNewAccount,_that.returnAllowed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( UnauthReason reason,  String? prefillEmail)  unauthenticated,required TResult Function()  guest,required TResult Function( Student student,  bool isNewAccount,  bool returnAllowed)  authenticated,}) {final _that = this;
switch (_that) {
case Unauthenticated():
return unauthenticated(_that.reason,_that.prefillEmail);case Guest():
return guest();case Authenticated():
return authenticated(_that.student,_that.isNewAccount,_that.returnAllowed);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( UnauthReason reason,  String? prefillEmail)?  unauthenticated,TResult? Function()?  guest,TResult? Function( Student student,  bool isNewAccount,  bool returnAllowed)?  authenticated,}) {final _that = this;
switch (_that) {
case Unauthenticated() when unauthenticated != null:
return unauthenticated(_that.reason,_that.prefillEmail);case Guest() when guest != null:
return guest();case Authenticated() when authenticated != null:
return authenticated(_that.student,_that.isNewAccount,_that.returnAllowed);case _:
  return null;

}
}

}

/// @nodoc


class Unauthenticated extends AuthState {
  const Unauthenticated({this.reason = UnauthReason.none, this.prefillEmail}): super._();
  

@JsonKey() final  UnauthReason reason;
 final  String? prefillEmail;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnauthenticatedCopyWith<Unauthenticated> get copyWith => _$UnauthenticatedCopyWithImpl<Unauthenticated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Unauthenticated&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.prefillEmail, prefillEmail) || other.prefillEmail == prefillEmail));
}


@override
int get hashCode => Object.hash(runtimeType,reason,prefillEmail);



}

/// @nodoc
abstract mixin class $UnauthenticatedCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory $UnauthenticatedCopyWith(Unauthenticated value, $Res Function(Unauthenticated) _then) = _$UnauthenticatedCopyWithImpl;
@useResult
$Res call({
 UnauthReason reason, String? prefillEmail
});




}
/// @nodoc
class _$UnauthenticatedCopyWithImpl<$Res>
    implements $UnauthenticatedCopyWith<$Res> {
  _$UnauthenticatedCopyWithImpl(this._self, this._then);

  final Unauthenticated _self;
  final $Res Function(Unauthenticated) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? prefillEmail = freezed,}) {
  return _then(Unauthenticated(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as UnauthReason,prefillEmail: freezed == prefillEmail ? _self.prefillEmail : prefillEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class Guest extends AuthState {
  const Guest(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Guest);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class Authenticated extends AuthState {
  const Authenticated({required this.student, this.isNewAccount = false, this.returnAllowed = true}): super._();
  

 final  Student student;
@JsonKey() final  bool isNewAccount;
@JsonKey() final  bool returnAllowed;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatedCopyWith<Authenticated> get copyWith => _$AuthenticatedCopyWithImpl<Authenticated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Authenticated&&(identical(other.student, student) || other.student == student)&&(identical(other.isNewAccount, isNewAccount) || other.isNewAccount == isNewAccount)&&(identical(other.returnAllowed, returnAllowed) || other.returnAllowed == returnAllowed));
}


@override
int get hashCode => Object.hash(runtimeType,student,isNewAccount,returnAllowed);



}

/// @nodoc
abstract mixin class $AuthenticatedCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory $AuthenticatedCopyWith(Authenticated value, $Res Function(Authenticated) _then) = _$AuthenticatedCopyWithImpl;
@useResult
$Res call({
 Student student, bool isNewAccount, bool returnAllowed
});




}
/// @nodoc
class _$AuthenticatedCopyWithImpl<$Res>
    implements $AuthenticatedCopyWith<$Res> {
  _$AuthenticatedCopyWithImpl(this._self, this._then);

  final Authenticated _self;
  final $Res Function(Authenticated) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? student = null,Object? isNewAccount = null,Object? returnAllowed = null,}) {
  return _then(Authenticated(
student: null == student ? _self.student : student // ignore: cast_nullable_to_non_nullable
as Student,isNewAccount: null == isNewAccount ? _self.isNewAccount : isNewAccount // ignore: cast_nullable_to_non_nullable
as bool,returnAllowed: null == returnAllowed ? _self.returnAllowed : returnAllowed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
