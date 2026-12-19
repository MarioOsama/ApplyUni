// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ContactState {

 ContactNameInput get name; PhoneInput get phone; ContactMessageInput get message; CountryOption get country; CountryCatalog? get catalog; Set<ContactField> get touched; FormzSubmissionStatus get status; bool get prefilled; bool get needsAccount; ContactSent? get sent;
/// Create a copy of ContactState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactStateCopyWith<ContactState> get copyWith => _$ContactStateCopyWithImpl<ContactState>(this as ContactState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactState&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.message, message) || other.message == message)&&(identical(other.country, country) || other.country == country)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&const DeepCollectionEquality().equals(other.touched, touched)&&(identical(other.status, status) || other.status == status)&&(identical(other.prefilled, prefilled) || other.prefilled == prefilled)&&(identical(other.needsAccount, needsAccount) || other.needsAccount == needsAccount)&&(identical(other.sent, sent) || other.sent == sent));
}


@override
int get hashCode => Object.hash(runtimeType,name,phone,message,country,catalog,const DeepCollectionEquality().hash(touched),status,prefilled,needsAccount,sent);



}

/// @nodoc
abstract mixin class $ContactStateCopyWith<$Res>  {
  factory $ContactStateCopyWith(ContactState value, $Res Function(ContactState) _then) = _$ContactStateCopyWithImpl;
@useResult
$Res call({
 ContactNameInput name, PhoneInput phone, ContactMessageInput message, CountryOption country, CountryCatalog? catalog, Set<ContactField> touched, FormzSubmissionStatus status, bool prefilled, bool needsAccount, ContactSent? sent
});




}
/// @nodoc
class _$ContactStateCopyWithImpl<$Res>
    implements $ContactStateCopyWith<$Res> {
  _$ContactStateCopyWithImpl(this._self, this._then);

  final ContactState _self;
  final $Res Function(ContactState) _then;

/// Create a copy of ContactState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,Object? message = null,Object? country = null,Object? catalog = freezed,Object? touched = null,Object? status = null,Object? prefilled = null,Object? needsAccount = null,Object? sent = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as ContactNameInput,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneInput,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as ContactMessageInput,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as CountryOption,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,touched: null == touched ? _self.touched : touched // ignore: cast_nullable_to_non_nullable
as Set<ContactField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,prefilled: null == prefilled ? _self.prefilled : prefilled // ignore: cast_nullable_to_non_nullable
as bool,needsAccount: null == needsAccount ? _self.needsAccount : needsAccount // ignore: cast_nullable_to_non_nullable
as bool,sent: freezed == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as ContactSent?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactState].
extension ContactStatePatterns on ContactState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactState value)  $default,){
final _that = this;
switch (_that) {
case _ContactState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactState value)?  $default,){
final _that = this;
switch (_that) {
case _ContactState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ContactNameInput name,  PhoneInput phone,  ContactMessageInput message,  CountryOption country,  CountryCatalog? catalog,  Set<ContactField> touched,  FormzSubmissionStatus status,  bool prefilled,  bool needsAccount,  ContactSent? sent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactState() when $default != null:
return $default(_that.name,_that.phone,_that.message,_that.country,_that.catalog,_that.touched,_that.status,_that.prefilled,_that.needsAccount,_that.sent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ContactNameInput name,  PhoneInput phone,  ContactMessageInput message,  CountryOption country,  CountryCatalog? catalog,  Set<ContactField> touched,  FormzSubmissionStatus status,  bool prefilled,  bool needsAccount,  ContactSent? sent)  $default,) {final _that = this;
switch (_that) {
case _ContactState():
return $default(_that.name,_that.phone,_that.message,_that.country,_that.catalog,_that.touched,_that.status,_that.prefilled,_that.needsAccount,_that.sent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ContactNameInput name,  PhoneInput phone,  ContactMessageInput message,  CountryOption country,  CountryCatalog? catalog,  Set<ContactField> touched,  FormzSubmissionStatus status,  bool prefilled,  bool needsAccount,  ContactSent? sent)?  $default,) {final _that = this;
switch (_that) {
case _ContactState() when $default != null:
return $default(_that.name,_that.phone,_that.message,_that.country,_that.catalog,_that.touched,_that.status,_that.prefilled,_that.needsAccount,_that.sent);case _:
  return null;

}
}

}

/// @nodoc


class _ContactState extends ContactState {
  const _ContactState({this.name = const ContactNameInput.pure(), this.phone = const PhoneInput.pure(), this.message = const ContactMessageInput.pure(), this.country = defaultContactCountry, this.catalog, final  Set<ContactField> touched = const <ContactField>{}, this.status = FormzSubmissionStatus.initial, this.prefilled = false, this.needsAccount = false, this.sent}): _touched = touched,super._();
  

@override@JsonKey() final  ContactNameInput name;
@override@JsonKey() final  PhoneInput phone;
@override@JsonKey() final  ContactMessageInput message;
@override@JsonKey() final  CountryOption country;
@override final  CountryCatalog? catalog;
 final  Set<ContactField> _touched;
@override@JsonKey() Set<ContactField> get touched {
  if (_touched is EqualUnmodifiableSetView) return _touched;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_touched);
}

@override@JsonKey() final  FormzSubmissionStatus status;
@override@JsonKey() final  bool prefilled;
@override@JsonKey() final  bool needsAccount;
@override final  ContactSent? sent;

/// Create a copy of ContactState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactStateCopyWith<_ContactState> get copyWith => __$ContactStateCopyWithImpl<_ContactState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactState&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.message, message) || other.message == message)&&(identical(other.country, country) || other.country == country)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&const DeepCollectionEquality().equals(other._touched, _touched)&&(identical(other.status, status) || other.status == status)&&(identical(other.prefilled, prefilled) || other.prefilled == prefilled)&&(identical(other.needsAccount, needsAccount) || other.needsAccount == needsAccount)&&(identical(other.sent, sent) || other.sent == sent));
}


@override
int get hashCode => Object.hash(runtimeType,name,phone,message,country,catalog,const DeepCollectionEquality().hash(_touched),status,prefilled,needsAccount,sent);



}

/// @nodoc
abstract mixin class _$ContactStateCopyWith<$Res> implements $ContactStateCopyWith<$Res> {
  factory _$ContactStateCopyWith(_ContactState value, $Res Function(_ContactState) _then) = __$ContactStateCopyWithImpl;
@override @useResult
$Res call({
 ContactNameInput name, PhoneInput phone, ContactMessageInput message, CountryOption country, CountryCatalog? catalog, Set<ContactField> touched, FormzSubmissionStatus status, bool prefilled, bool needsAccount, ContactSent? sent
});




}
/// @nodoc
class __$ContactStateCopyWithImpl<$Res>
    implements _$ContactStateCopyWith<$Res> {
  __$ContactStateCopyWithImpl(this._self, this._then);

  final _ContactState _self;
  final $Res Function(_ContactState) _then;

/// Create a copy of ContactState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,Object? message = null,Object? country = null,Object? catalog = freezed,Object? touched = null,Object? status = null,Object? prefilled = null,Object? needsAccount = null,Object? sent = freezed,}) {
  return _then(_ContactState(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as ContactNameInput,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneInput,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as ContactMessageInput,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as CountryOption,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,touched: null == touched ? _self._touched : touched // ignore: cast_nullable_to_non_nullable
as Set<ContactField>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FormzSubmissionStatus,prefilled: null == prefilled ? _self.prefilled : prefilled // ignore: cast_nullable_to_non_nullable
as bool,needsAccount: null == needsAccount ? _self.needsAccount : needsAccount // ignore: cast_nullable_to_non_nullable
as bool,sent: freezed == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as ContactSent?,
  ));
}


}

// dart format on
