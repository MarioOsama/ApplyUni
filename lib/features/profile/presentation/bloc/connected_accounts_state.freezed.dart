// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connected_accounts_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConnectedAccountsState {

 SignInMethods? get methods;// The providers this phone offers: Google, and Apple on iPhone only.
 List<SocialProvider> get offered;// What the providers shared, kept only while this screen is open: the
// phone never stores an email (spec 009 R4).
 Map<SocialProvider, String> get emails; ConnectStep get step;// The provider being connected, or the last one tried.
 SocialProvider? get provider; ConnectedAccountsNotice? get notice; ConnectPasswordInput get password; bool get passwordTouched; ConnectSheetError? get sheetError; Duration? get waitRemaining;// Set once, for the toast of ST.6; the page reports it shown.
 SocialProvider? get justConnected;
/// Create a copy of ConnectedAccountsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectedAccountsStateCopyWith<ConnectedAccountsState> get copyWith => _$ConnectedAccountsStateCopyWithImpl<ConnectedAccountsState>(this as ConnectedAccountsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectedAccountsState&&(identical(other.methods, methods) || other.methods == methods)&&const DeepCollectionEquality().equals(other.offered, offered)&&const DeepCollectionEquality().equals(other.emails, emails)&&(identical(other.step, step) || other.step == step)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.password, password) || other.password == password)&&(identical(other.passwordTouched, passwordTouched) || other.passwordTouched == passwordTouched)&&(identical(other.sheetError, sheetError) || other.sheetError == sheetError)&&(identical(other.waitRemaining, waitRemaining) || other.waitRemaining == waitRemaining)&&(identical(other.justConnected, justConnected) || other.justConnected == justConnected));
}


@override
int get hashCode => Object.hash(runtimeType,methods,const DeepCollectionEquality().hash(offered),const DeepCollectionEquality().hash(emails),step,provider,notice,password,passwordTouched,sheetError,waitRemaining,justConnected);



}

/// @nodoc
abstract mixin class $ConnectedAccountsStateCopyWith<$Res>  {
  factory $ConnectedAccountsStateCopyWith(ConnectedAccountsState value, $Res Function(ConnectedAccountsState) _then) = _$ConnectedAccountsStateCopyWithImpl;
@useResult
$Res call({
 SignInMethods? methods, List<SocialProvider> offered, Map<SocialProvider, String> emails, ConnectStep step, SocialProvider? provider, ConnectedAccountsNotice? notice, ConnectPasswordInput password, bool passwordTouched, ConnectSheetError? sheetError, Duration? waitRemaining, SocialProvider? justConnected
});




}
/// @nodoc
class _$ConnectedAccountsStateCopyWithImpl<$Res>
    implements $ConnectedAccountsStateCopyWith<$Res> {
  _$ConnectedAccountsStateCopyWithImpl(this._self, this._then);

  final ConnectedAccountsState _self;
  final $Res Function(ConnectedAccountsState) _then;

/// Create a copy of ConnectedAccountsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? methods = freezed,Object? offered = null,Object? emails = null,Object? step = null,Object? provider = freezed,Object? notice = freezed,Object? password = null,Object? passwordTouched = null,Object? sheetError = freezed,Object? waitRemaining = freezed,Object? justConnected = freezed,}) {
  return _then(_self.copyWith(
methods: freezed == methods ? _self.methods : methods // ignore: cast_nullable_to_non_nullable
as SignInMethods?,offered: null == offered ? _self.offered : offered // ignore: cast_nullable_to_non_nullable
as List<SocialProvider>,emails: null == emails ? _self.emails : emails // ignore: cast_nullable_to_non_nullable
as Map<SocialProvider, String>,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as ConnectStep,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as ConnectedAccountsNotice?,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as ConnectPasswordInput,passwordTouched: null == passwordTouched ? _self.passwordTouched : passwordTouched // ignore: cast_nullable_to_non_nullable
as bool,sheetError: freezed == sheetError ? _self.sheetError : sheetError // ignore: cast_nullable_to_non_nullable
as ConnectSheetError?,waitRemaining: freezed == waitRemaining ? _self.waitRemaining : waitRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,justConnected: freezed == justConnected ? _self.justConnected : justConnected // ignore: cast_nullable_to_non_nullable
as SocialProvider?,
  ));
}

}


/// Adds pattern-matching-related methods to [ConnectedAccountsState].
extension ConnectedAccountsStatePatterns on ConnectedAccountsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConnectedAccountsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConnectedAccountsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConnectedAccountsState value)  $default,){
final _that = this;
switch (_that) {
case _ConnectedAccountsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConnectedAccountsState value)?  $default,){
final _that = this;
switch (_that) {
case _ConnectedAccountsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SignInMethods? methods,  List<SocialProvider> offered,  Map<SocialProvider, String> emails,  ConnectStep step,  SocialProvider? provider,  ConnectedAccountsNotice? notice,  ConnectPasswordInput password,  bool passwordTouched,  ConnectSheetError? sheetError,  Duration? waitRemaining,  SocialProvider? justConnected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConnectedAccountsState() when $default != null:
return $default(_that.methods,_that.offered,_that.emails,_that.step,_that.provider,_that.notice,_that.password,_that.passwordTouched,_that.sheetError,_that.waitRemaining,_that.justConnected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SignInMethods? methods,  List<SocialProvider> offered,  Map<SocialProvider, String> emails,  ConnectStep step,  SocialProvider? provider,  ConnectedAccountsNotice? notice,  ConnectPasswordInput password,  bool passwordTouched,  ConnectSheetError? sheetError,  Duration? waitRemaining,  SocialProvider? justConnected)  $default,) {final _that = this;
switch (_that) {
case _ConnectedAccountsState():
return $default(_that.methods,_that.offered,_that.emails,_that.step,_that.provider,_that.notice,_that.password,_that.passwordTouched,_that.sheetError,_that.waitRemaining,_that.justConnected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SignInMethods? methods,  List<SocialProvider> offered,  Map<SocialProvider, String> emails,  ConnectStep step,  SocialProvider? provider,  ConnectedAccountsNotice? notice,  ConnectPasswordInput password,  bool passwordTouched,  ConnectSheetError? sheetError,  Duration? waitRemaining,  SocialProvider? justConnected)?  $default,) {final _that = this;
switch (_that) {
case _ConnectedAccountsState() when $default != null:
return $default(_that.methods,_that.offered,_that.emails,_that.step,_that.provider,_that.notice,_that.password,_that.passwordTouched,_that.sheetError,_that.waitRemaining,_that.justConnected);case _:
  return null;

}
}

}

/// @nodoc


class _ConnectedAccountsState extends ConnectedAccountsState {
  const _ConnectedAccountsState({this.methods, final  List<SocialProvider> offered = const <SocialProvider>[], final  Map<SocialProvider, String> emails = const <SocialProvider, String>{}, this.step = ConnectStep.idle, this.provider, this.notice, this.password = const ConnectPasswordInput.pure(), this.passwordTouched = false, this.sheetError, this.waitRemaining, this.justConnected}): _offered = offered,_emails = emails,super._();
  

@override final  SignInMethods? methods;
// The providers this phone offers: Google, and Apple on iPhone only.
 final  List<SocialProvider> _offered;
// The providers this phone offers: Google, and Apple on iPhone only.
@override@JsonKey() List<SocialProvider> get offered {
  if (_offered is EqualUnmodifiableListView) return _offered;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_offered);
}

// What the providers shared, kept only while this screen is open: the
// phone never stores an email (spec 009 R4).
 final  Map<SocialProvider, String> _emails;
// What the providers shared, kept only while this screen is open: the
// phone never stores an email (spec 009 R4).
@override@JsonKey() Map<SocialProvider, String> get emails {
  if (_emails is EqualUnmodifiableMapView) return _emails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_emails);
}

@override@JsonKey() final  ConnectStep step;
// The provider being connected, or the last one tried.
@override final  SocialProvider? provider;
@override final  ConnectedAccountsNotice? notice;
@override@JsonKey() final  ConnectPasswordInput password;
@override@JsonKey() final  bool passwordTouched;
@override final  ConnectSheetError? sheetError;
@override final  Duration? waitRemaining;
// Set once, for the toast of ST.6; the page reports it shown.
@override final  SocialProvider? justConnected;

/// Create a copy of ConnectedAccountsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConnectedAccountsStateCopyWith<_ConnectedAccountsState> get copyWith => __$ConnectedAccountsStateCopyWithImpl<_ConnectedAccountsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConnectedAccountsState&&(identical(other.methods, methods) || other.methods == methods)&&const DeepCollectionEquality().equals(other._offered, _offered)&&const DeepCollectionEquality().equals(other._emails, _emails)&&(identical(other.step, step) || other.step == step)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.password, password) || other.password == password)&&(identical(other.passwordTouched, passwordTouched) || other.passwordTouched == passwordTouched)&&(identical(other.sheetError, sheetError) || other.sheetError == sheetError)&&(identical(other.waitRemaining, waitRemaining) || other.waitRemaining == waitRemaining)&&(identical(other.justConnected, justConnected) || other.justConnected == justConnected));
}


@override
int get hashCode => Object.hash(runtimeType,methods,const DeepCollectionEquality().hash(_offered),const DeepCollectionEquality().hash(_emails),step,provider,notice,password,passwordTouched,sheetError,waitRemaining,justConnected);



}

/// @nodoc
abstract mixin class _$ConnectedAccountsStateCopyWith<$Res> implements $ConnectedAccountsStateCopyWith<$Res> {
  factory _$ConnectedAccountsStateCopyWith(_ConnectedAccountsState value, $Res Function(_ConnectedAccountsState) _then) = __$ConnectedAccountsStateCopyWithImpl;
@override @useResult
$Res call({
 SignInMethods? methods, List<SocialProvider> offered, Map<SocialProvider, String> emails, ConnectStep step, SocialProvider? provider, ConnectedAccountsNotice? notice, ConnectPasswordInput password, bool passwordTouched, ConnectSheetError? sheetError, Duration? waitRemaining, SocialProvider? justConnected
});




}
/// @nodoc
class __$ConnectedAccountsStateCopyWithImpl<$Res>
    implements _$ConnectedAccountsStateCopyWith<$Res> {
  __$ConnectedAccountsStateCopyWithImpl(this._self, this._then);

  final _ConnectedAccountsState _self;
  final $Res Function(_ConnectedAccountsState) _then;

/// Create a copy of ConnectedAccountsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? methods = freezed,Object? offered = null,Object? emails = null,Object? step = null,Object? provider = freezed,Object? notice = freezed,Object? password = null,Object? passwordTouched = null,Object? sheetError = freezed,Object? waitRemaining = freezed,Object? justConnected = freezed,}) {
  return _then(_ConnectedAccountsState(
methods: freezed == methods ? _self.methods : methods // ignore: cast_nullable_to_non_nullable
as SignInMethods?,offered: null == offered ? _self._offered : offered // ignore: cast_nullable_to_non_nullable
as List<SocialProvider>,emails: null == emails ? _self._emails : emails // ignore: cast_nullable_to_non_nullable
as Map<SocialProvider, String>,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as ConnectStep,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialProvider?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as ConnectedAccountsNotice?,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as ConnectPasswordInput,passwordTouched: null == passwordTouched ? _self.passwordTouched : passwordTouched // ignore: cast_nullable_to_non_nullable
as bool,sheetError: freezed == sheetError ? _self.sheetError : sheetError // ignore: cast_nullable_to_non_nullable
as ConnectSheetError?,waitRemaining: freezed == waitRemaining ? _self.waitRemaining : waitRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,justConnected: freezed == justConnected ? _self.justConnected : justConnected // ignore: cast_nullable_to_non_nullable
as SocialProvider?,
  ));
}


}

// dart format on
