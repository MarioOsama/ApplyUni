// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'social_sign_in_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SocialSignInState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialSignInState);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $SocialSignInStateCopyWith<$Res>  {
$SocialSignInStateCopyWith(SocialSignInState _, $Res Function(SocialSignInState) __);
}


/// Adds pattern-matching-related methods to [SocialSignInState].
extension SocialSignInStatePatterns on SocialSignInState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SocialSignInIdle value)?  idle,TResult Function( SocialSignInInProgress value)?  inProgress,TResult Function( SocialSignInDisabled value)?  disabled,TResult Function( SocialSignInDone value)?  done,TResult Function( SocialSignInPending value)?  pending,TResult Function( SocialSignInErrored value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SocialSignInIdle() when idle != null:
return idle(_that);case SocialSignInInProgress() when inProgress != null:
return inProgress(_that);case SocialSignInDisabled() when disabled != null:
return disabled(_that);case SocialSignInDone() when done != null:
return done(_that);case SocialSignInPending() when pending != null:
return pending(_that);case SocialSignInErrored() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SocialSignInIdle value)  idle,required TResult Function( SocialSignInInProgress value)  inProgress,required TResult Function( SocialSignInDisabled value)  disabled,required TResult Function( SocialSignInDone value)  done,required TResult Function( SocialSignInPending value)  pending,required TResult Function( SocialSignInErrored value)  error,}){
final _that = this;
switch (_that) {
case SocialSignInIdle():
return idle(_that);case SocialSignInInProgress():
return inProgress(_that);case SocialSignInDisabled():
return disabled(_that);case SocialSignInDone():
return done(_that);case SocialSignInPending():
return pending(_that);case SocialSignInErrored():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SocialSignInIdle value)?  idle,TResult? Function( SocialSignInInProgress value)?  inProgress,TResult? Function( SocialSignInDisabled value)?  disabled,TResult? Function( SocialSignInDone value)?  done,TResult? Function( SocialSignInPending value)?  pending,TResult? Function( SocialSignInErrored value)?  error,}){
final _that = this;
switch (_that) {
case SocialSignInIdle() when idle != null:
return idle(_that);case SocialSignInInProgress() when inProgress != null:
return inProgress(_that);case SocialSignInDisabled() when disabled != null:
return disabled(_that);case SocialSignInDone() when done != null:
return done(_that);case SocialSignInPending() when pending != null:
return pending(_that);case SocialSignInErrored() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( SocialProvider provider)?  inProgress,TResult Function()?  disabled,TResult Function( Session session)?  done,TResult Function( SocialPendingStep step)?  pending,TResult Function( SocialSignInError reason,  SocialProvider provider,  SocialProvider? otherMethod)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SocialSignInIdle() when idle != null:
return idle();case SocialSignInInProgress() when inProgress != null:
return inProgress(_that.provider);case SocialSignInDisabled() when disabled != null:
return disabled();case SocialSignInDone() when done != null:
return done(_that.session);case SocialSignInPending() when pending != null:
return pending(_that.step);case SocialSignInErrored() when error != null:
return error(_that.reason,_that.provider,_that.otherMethod);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( SocialProvider provider)  inProgress,required TResult Function()  disabled,required TResult Function( Session session)  done,required TResult Function( SocialPendingStep step)  pending,required TResult Function( SocialSignInError reason,  SocialProvider provider,  SocialProvider? otherMethod)  error,}) {final _that = this;
switch (_that) {
case SocialSignInIdle():
return idle();case SocialSignInInProgress():
return inProgress(_that.provider);case SocialSignInDisabled():
return disabled();case SocialSignInDone():
return done(_that.session);case SocialSignInPending():
return pending(_that.step);case SocialSignInErrored():
return error(_that.reason,_that.provider,_that.otherMethod);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( SocialProvider provider)?  inProgress,TResult? Function()?  disabled,TResult? Function( Session session)?  done,TResult? Function( SocialPendingStep step)?  pending,TResult? Function( SocialSignInError reason,  SocialProvider provider,  SocialProvider? otherMethod)?  error,}) {final _that = this;
switch (_that) {
case SocialSignInIdle() when idle != null:
return idle();case SocialSignInInProgress() when inProgress != null:
return inProgress(_that.provider);case SocialSignInDisabled() when disabled != null:
return disabled();case SocialSignInDone() when done != null:
return done(_that.session);case SocialSignInPending() when pending != null:
return pending(_that.step);case SocialSignInErrored() when error != null:
return error(_that.reason,_that.provider,_that.otherMethod);case _:
  return null;

}
}

}

/// @nodoc


class SocialSignInIdle extends SocialSignInState {
  const SocialSignInIdle(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialSignInIdle);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class SocialSignInInProgress extends SocialSignInState {
  const SocialSignInInProgress(this.provider): super._();
  

 final  SocialProvider provider;

/// Create a copy of SocialSignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SocialSignInInProgressCopyWith<SocialSignInInProgress> get copyWith => _$SocialSignInInProgressCopyWithImpl<SocialSignInInProgress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialSignInInProgress&&(identical(other.provider, provider) || other.provider == provider));
}


@override
int get hashCode => Object.hash(runtimeType,provider);



}

/// @nodoc
abstract mixin class $SocialSignInInProgressCopyWith<$Res> implements $SocialSignInStateCopyWith<$Res> {
  factory $SocialSignInInProgressCopyWith(SocialSignInInProgress value, $Res Function(SocialSignInInProgress) _then) = _$SocialSignInInProgressCopyWithImpl;
@useResult
$Res call({
 SocialProvider provider
});




}
/// @nodoc
class _$SocialSignInInProgressCopyWithImpl<$Res>
    implements $SocialSignInInProgressCopyWith<$Res> {
  _$SocialSignInInProgressCopyWithImpl(this._self, this._then);

  final SocialSignInInProgress _self;
  final $Res Function(SocialSignInInProgress) _then;

/// Create a copy of SocialSignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? provider = null,}) {
  return _then(SocialSignInInProgress(
null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider,
  ));
}


}

/// @nodoc


class SocialSignInDisabled extends SocialSignInState {
  const SocialSignInDisabled(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialSignInDisabled);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class SocialSignInDone extends SocialSignInState {
  const SocialSignInDone(this.session): super._();
  

 final  Session session;

/// Create a copy of SocialSignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SocialSignInDoneCopyWith<SocialSignInDone> get copyWith => _$SocialSignInDoneCopyWithImpl<SocialSignInDone>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialSignInDone&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode => Object.hash(runtimeType,session);



}

/// @nodoc
abstract mixin class $SocialSignInDoneCopyWith<$Res> implements $SocialSignInStateCopyWith<$Res> {
  factory $SocialSignInDoneCopyWith(SocialSignInDone value, $Res Function(SocialSignInDone) _then) = _$SocialSignInDoneCopyWithImpl;
@useResult
$Res call({
 Session session
});




}
/// @nodoc
class _$SocialSignInDoneCopyWithImpl<$Res>
    implements $SocialSignInDoneCopyWith<$Res> {
  _$SocialSignInDoneCopyWithImpl(this._self, this._then);

  final SocialSignInDone _self;
  final $Res Function(SocialSignInDone) _then;

/// Create a copy of SocialSignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? session = null,}) {
  return _then(SocialSignInDone(
null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session,
  ));
}


}

/// @nodoc


class SocialSignInPending extends SocialSignInState {
  const SocialSignInPending(this.step): super._();
  

 final  SocialPendingStep step;

/// Create a copy of SocialSignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SocialSignInPendingCopyWith<SocialSignInPending> get copyWith => _$SocialSignInPendingCopyWithImpl<SocialSignInPending>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialSignInPending&&(identical(other.step, step) || other.step == step));
}


@override
int get hashCode => Object.hash(runtimeType,step);



}

/// @nodoc
abstract mixin class $SocialSignInPendingCopyWith<$Res> implements $SocialSignInStateCopyWith<$Res> {
  factory $SocialSignInPendingCopyWith(SocialSignInPending value, $Res Function(SocialSignInPending) _then) = _$SocialSignInPendingCopyWithImpl;
@useResult
$Res call({
 SocialPendingStep step
});




}
/// @nodoc
class _$SocialSignInPendingCopyWithImpl<$Res>
    implements $SocialSignInPendingCopyWith<$Res> {
  _$SocialSignInPendingCopyWithImpl(this._self, this._then);

  final SocialSignInPending _self;
  final $Res Function(SocialSignInPending) _then;

/// Create a copy of SocialSignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? step = null,}) {
  return _then(SocialSignInPending(
null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as SocialPendingStep,
  ));
}


}

/// @nodoc


class SocialSignInErrored extends SocialSignInState {
  const SocialSignInErrored(this.reason, {required this.provider, this.otherMethod}): super._();
  

 final  SocialSignInError reason;
 final  SocialProvider provider;
 final  SocialProvider? otherMethod;

/// Create a copy of SocialSignInState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SocialSignInErroredCopyWith<SocialSignInErrored> get copyWith => _$SocialSignInErroredCopyWithImpl<SocialSignInErrored>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialSignInErrored&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.otherMethod, otherMethod) || other.otherMethod == otherMethod));
}


@override
int get hashCode => Object.hash(runtimeType,reason,provider,otherMethod);



}

/// @nodoc
abstract mixin class $SocialSignInErroredCopyWith<$Res> implements $SocialSignInStateCopyWith<$Res> {
  factory $SocialSignInErroredCopyWith(SocialSignInErrored value, $Res Function(SocialSignInErrored) _then) = _$SocialSignInErroredCopyWithImpl;
@useResult
$Res call({
 SocialSignInError reason, SocialProvider provider, SocialProvider? otherMethod
});




}
/// @nodoc
class _$SocialSignInErroredCopyWithImpl<$Res>
    implements $SocialSignInErroredCopyWith<$Res> {
  _$SocialSignInErroredCopyWithImpl(this._self, this._then);

  final SocialSignInErrored _self;
  final $Res Function(SocialSignInErrored) _then;

/// Create a copy of SocialSignInState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? provider = null,Object? otherMethod = freezed,}) {
  return _then(SocialSignInErrored(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as SocialSignInError,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider,otherMethod: freezed == otherMethod ? _self.otherMethod : otherMethod // ignore: cast_nullable_to_non_nullable
as SocialProvider?,
  ));
}


}

// dart format on
