// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $AuthEventCopyWith<$Res>  {
$AuthEventCopyWith(AuthEvent _, $Res Function(AuthEvent) __);
}


/// Adds pattern-matching-related methods to [AuthEvent].
extension AuthEventPatterns on AuthEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthSignedIn value)?  signedIn,TResult Function( AuthAccountCreated value)?  accountCreated,TResult Function( AuthCreatedButSignInFailed value)?  createdButSignInFailed,TResult Function( AuthPasswordResetButSignInFailed value)?  passwordResetButSignInFailed,TResult Function( AuthWelcomeAcknowledged value)?  welcomeAcknowledged,TResult Function( AuthSignInNoticeShown value)?  signInNoticeShown,TResult Function( AuthGuestRequested value)?  guestRequested,TResult Function( AuthSignOutRequested value)?  signOutRequested,TResult Function( AuthAccountDeleted value)?  accountDeleted,TResult Function( AuthSessionExpired value)?  sessionExpired,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthSignedIn() when signedIn != null:
return signedIn(_that);case AuthAccountCreated() when accountCreated != null:
return accountCreated(_that);case AuthCreatedButSignInFailed() when createdButSignInFailed != null:
return createdButSignInFailed(_that);case AuthPasswordResetButSignInFailed() when passwordResetButSignInFailed != null:
return passwordResetButSignInFailed(_that);case AuthWelcomeAcknowledged() when welcomeAcknowledged != null:
return welcomeAcknowledged(_that);case AuthSignInNoticeShown() when signInNoticeShown != null:
return signInNoticeShown(_that);case AuthGuestRequested() when guestRequested != null:
return guestRequested(_that);case AuthSignOutRequested() when signOutRequested != null:
return signOutRequested(_that);case AuthAccountDeleted() when accountDeleted != null:
return accountDeleted(_that);case AuthSessionExpired() when sessionExpired != null:
return sessionExpired(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthSignedIn value)  signedIn,required TResult Function( AuthAccountCreated value)  accountCreated,required TResult Function( AuthCreatedButSignInFailed value)  createdButSignInFailed,required TResult Function( AuthPasswordResetButSignInFailed value)  passwordResetButSignInFailed,required TResult Function( AuthWelcomeAcknowledged value)  welcomeAcknowledged,required TResult Function( AuthSignInNoticeShown value)  signInNoticeShown,required TResult Function( AuthGuestRequested value)  guestRequested,required TResult Function( AuthSignOutRequested value)  signOutRequested,required TResult Function( AuthAccountDeleted value)  accountDeleted,required TResult Function( AuthSessionExpired value)  sessionExpired,}){
final _that = this;
switch (_that) {
case AuthSignedIn():
return signedIn(_that);case AuthAccountCreated():
return accountCreated(_that);case AuthCreatedButSignInFailed():
return createdButSignInFailed(_that);case AuthPasswordResetButSignInFailed():
return passwordResetButSignInFailed(_that);case AuthWelcomeAcknowledged():
return welcomeAcknowledged(_that);case AuthSignInNoticeShown():
return signInNoticeShown(_that);case AuthGuestRequested():
return guestRequested(_that);case AuthSignOutRequested():
return signOutRequested(_that);case AuthAccountDeleted():
return accountDeleted(_that);case AuthSessionExpired():
return sessionExpired(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthSignedIn value)?  signedIn,TResult? Function( AuthAccountCreated value)?  accountCreated,TResult? Function( AuthCreatedButSignInFailed value)?  createdButSignInFailed,TResult? Function( AuthPasswordResetButSignInFailed value)?  passwordResetButSignInFailed,TResult? Function( AuthWelcomeAcknowledged value)?  welcomeAcknowledged,TResult? Function( AuthSignInNoticeShown value)?  signInNoticeShown,TResult? Function( AuthGuestRequested value)?  guestRequested,TResult? Function( AuthSignOutRequested value)?  signOutRequested,TResult? Function( AuthAccountDeleted value)?  accountDeleted,TResult? Function( AuthSessionExpired value)?  sessionExpired,}){
final _that = this;
switch (_that) {
case AuthSignedIn() when signedIn != null:
return signedIn(_that);case AuthAccountCreated() when accountCreated != null:
return accountCreated(_that);case AuthCreatedButSignInFailed() when createdButSignInFailed != null:
return createdButSignInFailed(_that);case AuthPasswordResetButSignInFailed() when passwordResetButSignInFailed != null:
return passwordResetButSignInFailed(_that);case AuthWelcomeAcknowledged() when welcomeAcknowledged != null:
return welcomeAcknowledged(_that);case AuthSignInNoticeShown() when signInNoticeShown != null:
return signInNoticeShown(_that);case AuthGuestRequested() when guestRequested != null:
return guestRequested(_that);case AuthSignOutRequested() when signOutRequested != null:
return signOutRequested(_that);case AuthAccountDeleted() when accountDeleted != null:
return accountDeleted(_that);case AuthSessionExpired() when sessionExpired != null:
return sessionExpired(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Session session)?  signedIn,TResult Function( Session session)?  accountCreated,TResult Function( String email)?  createdButSignInFailed,TResult Function( String email)?  passwordResetButSignInFailed,TResult Function()?  welcomeAcknowledged,TResult Function()?  signInNoticeShown,TResult Function()?  guestRequested,TResult Function()?  signOutRequested,TResult Function()?  accountDeleted,TResult Function()?  sessionExpired,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthSignedIn() when signedIn != null:
return signedIn(_that.session);case AuthAccountCreated() when accountCreated != null:
return accountCreated(_that.session);case AuthCreatedButSignInFailed() when createdButSignInFailed != null:
return createdButSignInFailed(_that.email);case AuthPasswordResetButSignInFailed() when passwordResetButSignInFailed != null:
return passwordResetButSignInFailed(_that.email);case AuthWelcomeAcknowledged() when welcomeAcknowledged != null:
return welcomeAcknowledged();case AuthSignInNoticeShown() when signInNoticeShown != null:
return signInNoticeShown();case AuthGuestRequested() when guestRequested != null:
return guestRequested();case AuthSignOutRequested() when signOutRequested != null:
return signOutRequested();case AuthAccountDeleted() when accountDeleted != null:
return accountDeleted();case AuthSessionExpired() when sessionExpired != null:
return sessionExpired();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Session session)  signedIn,required TResult Function( Session session)  accountCreated,required TResult Function( String email)  createdButSignInFailed,required TResult Function( String email)  passwordResetButSignInFailed,required TResult Function()  welcomeAcknowledged,required TResult Function()  signInNoticeShown,required TResult Function()  guestRequested,required TResult Function()  signOutRequested,required TResult Function()  accountDeleted,required TResult Function()  sessionExpired,}) {final _that = this;
switch (_that) {
case AuthSignedIn():
return signedIn(_that.session);case AuthAccountCreated():
return accountCreated(_that.session);case AuthCreatedButSignInFailed():
return createdButSignInFailed(_that.email);case AuthPasswordResetButSignInFailed():
return passwordResetButSignInFailed(_that.email);case AuthWelcomeAcknowledged():
return welcomeAcknowledged();case AuthSignInNoticeShown():
return signInNoticeShown();case AuthGuestRequested():
return guestRequested();case AuthSignOutRequested():
return signOutRequested();case AuthAccountDeleted():
return accountDeleted();case AuthSessionExpired():
return sessionExpired();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Session session)?  signedIn,TResult? Function( Session session)?  accountCreated,TResult? Function( String email)?  createdButSignInFailed,TResult? Function( String email)?  passwordResetButSignInFailed,TResult? Function()?  welcomeAcknowledged,TResult? Function()?  signInNoticeShown,TResult? Function()?  guestRequested,TResult? Function()?  signOutRequested,TResult? Function()?  accountDeleted,TResult? Function()?  sessionExpired,}) {final _that = this;
switch (_that) {
case AuthSignedIn() when signedIn != null:
return signedIn(_that.session);case AuthAccountCreated() when accountCreated != null:
return accountCreated(_that.session);case AuthCreatedButSignInFailed() when createdButSignInFailed != null:
return createdButSignInFailed(_that.email);case AuthPasswordResetButSignInFailed() when passwordResetButSignInFailed != null:
return passwordResetButSignInFailed(_that.email);case AuthWelcomeAcknowledged() when welcomeAcknowledged != null:
return welcomeAcknowledged();case AuthSignInNoticeShown() when signInNoticeShown != null:
return signInNoticeShown();case AuthGuestRequested() when guestRequested != null:
return guestRequested();case AuthSignOutRequested() when signOutRequested != null:
return signOutRequested();case AuthAccountDeleted() when accountDeleted != null:
return accountDeleted();case AuthSessionExpired() when sessionExpired != null:
return sessionExpired();case _:
  return null;

}
}

}

/// @nodoc


class AuthSignedIn extends AuthEvent {
  const AuthSignedIn(this.session): super._();
  

 final  Session session;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthSignedInCopyWith<AuthSignedIn> get copyWith => _$AuthSignedInCopyWithImpl<AuthSignedIn>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSignedIn&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode => Object.hash(runtimeType,session);



}

/// @nodoc
abstract mixin class $AuthSignedInCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthSignedInCopyWith(AuthSignedIn value, $Res Function(AuthSignedIn) _then) = _$AuthSignedInCopyWithImpl;
@useResult
$Res call({
 Session session
});




}
/// @nodoc
class _$AuthSignedInCopyWithImpl<$Res>
    implements $AuthSignedInCopyWith<$Res> {
  _$AuthSignedInCopyWithImpl(this._self, this._then);

  final AuthSignedIn _self;
  final $Res Function(AuthSignedIn) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? session = null,}) {
  return _then(AuthSignedIn(
null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session,
  ));
}


}

/// @nodoc


class AuthAccountCreated extends AuthEvent {
  const AuthAccountCreated(this.session): super._();
  

 final  Session session;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthAccountCreatedCopyWith<AuthAccountCreated> get copyWith => _$AuthAccountCreatedCopyWithImpl<AuthAccountCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthAccountCreated&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode => Object.hash(runtimeType,session);



}

/// @nodoc
abstract mixin class $AuthAccountCreatedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthAccountCreatedCopyWith(AuthAccountCreated value, $Res Function(AuthAccountCreated) _then) = _$AuthAccountCreatedCopyWithImpl;
@useResult
$Res call({
 Session session
});




}
/// @nodoc
class _$AuthAccountCreatedCopyWithImpl<$Res>
    implements $AuthAccountCreatedCopyWith<$Res> {
  _$AuthAccountCreatedCopyWithImpl(this._self, this._then);

  final AuthAccountCreated _self;
  final $Res Function(AuthAccountCreated) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? session = null,}) {
  return _then(AuthAccountCreated(
null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session,
  ));
}


}

/// @nodoc


class AuthCreatedButSignInFailed extends AuthEvent {
  const AuthCreatedButSignInFailed(this.email): super._();
  

 final  String email;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthCreatedButSignInFailedCopyWith<AuthCreatedButSignInFailed> get copyWith => _$AuthCreatedButSignInFailedCopyWithImpl<AuthCreatedButSignInFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthCreatedButSignInFailed&&(identical(other.email, email) || other.email == email));
}


@override
int get hashCode => Object.hash(runtimeType,email);



}

/// @nodoc
abstract mixin class $AuthCreatedButSignInFailedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthCreatedButSignInFailedCopyWith(AuthCreatedButSignInFailed value, $Res Function(AuthCreatedButSignInFailed) _then) = _$AuthCreatedButSignInFailedCopyWithImpl;
@useResult
$Res call({
 String email
});




}
/// @nodoc
class _$AuthCreatedButSignInFailedCopyWithImpl<$Res>
    implements $AuthCreatedButSignInFailedCopyWith<$Res> {
  _$AuthCreatedButSignInFailedCopyWithImpl(this._self, this._then);

  final AuthCreatedButSignInFailed _self;
  final $Res Function(AuthCreatedButSignInFailed) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,}) {
  return _then(AuthCreatedButSignInFailed(
null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthPasswordResetButSignInFailed extends AuthEvent {
  const AuthPasswordResetButSignInFailed(this.email): super._();
  

 final  String email;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthPasswordResetButSignInFailedCopyWith<AuthPasswordResetButSignInFailed> get copyWith => _$AuthPasswordResetButSignInFailedCopyWithImpl<AuthPasswordResetButSignInFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthPasswordResetButSignInFailed&&(identical(other.email, email) || other.email == email));
}


@override
int get hashCode => Object.hash(runtimeType,email);



}

/// @nodoc
abstract mixin class $AuthPasswordResetButSignInFailedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthPasswordResetButSignInFailedCopyWith(AuthPasswordResetButSignInFailed value, $Res Function(AuthPasswordResetButSignInFailed) _then) = _$AuthPasswordResetButSignInFailedCopyWithImpl;
@useResult
$Res call({
 String email
});




}
/// @nodoc
class _$AuthPasswordResetButSignInFailedCopyWithImpl<$Res>
    implements $AuthPasswordResetButSignInFailedCopyWith<$Res> {
  _$AuthPasswordResetButSignInFailedCopyWithImpl(this._self, this._then);

  final AuthPasswordResetButSignInFailed _self;
  final $Res Function(AuthPasswordResetButSignInFailed) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,}) {
  return _then(AuthPasswordResetButSignInFailed(
null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthWelcomeAcknowledged extends AuthEvent {
  const AuthWelcomeAcknowledged(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthWelcomeAcknowledged);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class AuthSignInNoticeShown extends AuthEvent {
  const AuthSignInNoticeShown(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSignInNoticeShown);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class AuthGuestRequested extends AuthEvent {
  const AuthGuestRequested(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthGuestRequested);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSignOutRequested);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class AuthAccountDeleted extends AuthEvent {
  const AuthAccountDeleted(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthAccountDeleted);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSessionExpired);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
