// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'apply_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ApplyFormState {

 String get ownerUserId; FullNameInput get fullName; PhoneInput get phone; CountryOption get country; CountryCatalog? get catalog; String? get homeCountryIso; CountryChoices? get countryChoices; ApplyCountriesStatus get countriesStatus; Selection? get selection; bool get showErrors; Set<ApplyField> get serverFieldErrors;
/// Create a copy of ApplyFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplyFormStateCopyWith<ApplyFormState> get copyWith => _$ApplyFormStateCopyWithImpl<ApplyFormState>(this as ApplyFormState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplyFormState&&(identical(other.ownerUserId, ownerUserId) || other.ownerUserId == ownerUserId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.country, country) || other.country == country)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&(identical(other.homeCountryIso, homeCountryIso) || other.homeCountryIso == homeCountryIso)&&(identical(other.countryChoices, countryChoices) || other.countryChoices == countryChoices)&&(identical(other.countriesStatus, countriesStatus) || other.countriesStatus == countriesStatus)&&(identical(other.selection, selection) || other.selection == selection)&&(identical(other.showErrors, showErrors) || other.showErrors == showErrors)&&const DeepCollectionEquality().equals(other.serverFieldErrors, serverFieldErrors));
}


@override
int get hashCode => Object.hash(runtimeType,ownerUserId,fullName,phone,country,catalog,homeCountryIso,countryChoices,countriesStatus,selection,showErrors,const DeepCollectionEquality().hash(serverFieldErrors));



}

/// @nodoc
abstract mixin class $ApplyFormStateCopyWith<$Res>  {
  factory $ApplyFormStateCopyWith(ApplyFormState value, $Res Function(ApplyFormState) _then) = _$ApplyFormStateCopyWithImpl;
@useResult
$Res call({
 String ownerUserId, FullNameInput fullName, PhoneInput phone, CountryOption country, CountryCatalog? catalog, String? homeCountryIso, CountryChoices? countryChoices, ApplyCountriesStatus countriesStatus, Selection? selection, bool showErrors, Set<ApplyField> serverFieldErrors
});




}
/// @nodoc
class _$ApplyFormStateCopyWithImpl<$Res>
    implements $ApplyFormStateCopyWith<$Res> {
  _$ApplyFormStateCopyWithImpl(this._self, this._then);

  final ApplyFormState _self;
  final $Res Function(ApplyFormState) _then;

/// Create a copy of ApplyFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownerUserId = null,Object? fullName = null,Object? phone = null,Object? country = null,Object? catalog = freezed,Object? homeCountryIso = freezed,Object? countryChoices = freezed,Object? countriesStatus = null,Object? selection = freezed,Object? showErrors = null,Object? serverFieldErrors = null,}) {
  return _then(_self.copyWith(
ownerUserId: null == ownerUserId ? _self.ownerUserId : ownerUserId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as FullNameInput,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneInput,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as CountryOption,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,homeCountryIso: freezed == homeCountryIso ? _self.homeCountryIso : homeCountryIso // ignore: cast_nullable_to_non_nullable
as String?,countryChoices: freezed == countryChoices ? _self.countryChoices : countryChoices // ignore: cast_nullable_to_non_nullable
as CountryChoices?,countriesStatus: null == countriesStatus ? _self.countriesStatus : countriesStatus // ignore: cast_nullable_to_non_nullable
as ApplyCountriesStatus,selection: freezed == selection ? _self.selection : selection // ignore: cast_nullable_to_non_nullable
as Selection?,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,serverFieldErrors: null == serverFieldErrors ? _self.serverFieldErrors : serverFieldErrors // ignore: cast_nullable_to_non_nullable
as Set<ApplyField>,
  ));
}

}


/// Adds pattern-matching-related methods to [ApplyFormState].
extension ApplyFormStatePatterns on ApplyFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApplyFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApplyFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApplyFormState value)  $default,){
final _that = this;
switch (_that) {
case _ApplyFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApplyFormState value)?  $default,){
final _that = this;
switch (_that) {
case _ApplyFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ownerUserId,  FullNameInput fullName,  PhoneInput phone,  CountryOption country,  CountryCatalog? catalog,  String? homeCountryIso,  CountryChoices? countryChoices,  ApplyCountriesStatus countriesStatus,  Selection? selection,  bool showErrors,  Set<ApplyField> serverFieldErrors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApplyFormState() when $default != null:
return $default(_that.ownerUserId,_that.fullName,_that.phone,_that.country,_that.catalog,_that.homeCountryIso,_that.countryChoices,_that.countriesStatus,_that.selection,_that.showErrors,_that.serverFieldErrors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ownerUserId,  FullNameInput fullName,  PhoneInput phone,  CountryOption country,  CountryCatalog? catalog,  String? homeCountryIso,  CountryChoices? countryChoices,  ApplyCountriesStatus countriesStatus,  Selection? selection,  bool showErrors,  Set<ApplyField> serverFieldErrors)  $default,) {final _that = this;
switch (_that) {
case _ApplyFormState():
return $default(_that.ownerUserId,_that.fullName,_that.phone,_that.country,_that.catalog,_that.homeCountryIso,_that.countryChoices,_that.countriesStatus,_that.selection,_that.showErrors,_that.serverFieldErrors);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ownerUserId,  FullNameInput fullName,  PhoneInput phone,  CountryOption country,  CountryCatalog? catalog,  String? homeCountryIso,  CountryChoices? countryChoices,  ApplyCountriesStatus countriesStatus,  Selection? selection,  bool showErrors,  Set<ApplyField> serverFieldErrors)?  $default,) {final _that = this;
switch (_that) {
case _ApplyFormState() when $default != null:
return $default(_that.ownerUserId,_that.fullName,_that.phone,_that.country,_that.catalog,_that.homeCountryIso,_that.countryChoices,_that.countriesStatus,_that.selection,_that.showErrors,_that.serverFieldErrors);case _:
  return null;

}
}

}

/// @nodoc


class _ApplyFormState extends ApplyFormState {
  const _ApplyFormState({required this.ownerUserId, required this.fullName, required this.phone, required this.country, this.catalog, this.homeCountryIso, this.countryChoices, this.countriesStatus = ApplyCountriesStatus.loading, this.selection, this.showErrors = false, final  Set<ApplyField> serverFieldErrors = const <ApplyField>{}}): _serverFieldErrors = serverFieldErrors,super._();
  

@override final  String ownerUserId;
@override final  FullNameInput fullName;
@override final  PhoneInput phone;
@override final  CountryOption country;
@override final  CountryCatalog? catalog;
@override final  String? homeCountryIso;
@override final  CountryChoices? countryChoices;
@override@JsonKey() final  ApplyCountriesStatus countriesStatus;
@override final  Selection? selection;
@override@JsonKey() final  bool showErrors;
 final  Set<ApplyField> _serverFieldErrors;
@override@JsonKey() Set<ApplyField> get serverFieldErrors {
  if (_serverFieldErrors is EqualUnmodifiableSetView) return _serverFieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_serverFieldErrors);
}


/// Create a copy of ApplyFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApplyFormStateCopyWith<_ApplyFormState> get copyWith => __$ApplyFormStateCopyWithImpl<_ApplyFormState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApplyFormState&&(identical(other.ownerUserId, ownerUserId) || other.ownerUserId == ownerUserId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.country, country) || other.country == country)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&(identical(other.homeCountryIso, homeCountryIso) || other.homeCountryIso == homeCountryIso)&&(identical(other.countryChoices, countryChoices) || other.countryChoices == countryChoices)&&(identical(other.countriesStatus, countriesStatus) || other.countriesStatus == countriesStatus)&&(identical(other.selection, selection) || other.selection == selection)&&(identical(other.showErrors, showErrors) || other.showErrors == showErrors)&&const DeepCollectionEquality().equals(other._serverFieldErrors, _serverFieldErrors));
}


@override
int get hashCode => Object.hash(runtimeType,ownerUserId,fullName,phone,country,catalog,homeCountryIso,countryChoices,countriesStatus,selection,showErrors,const DeepCollectionEquality().hash(_serverFieldErrors));



}

/// @nodoc
abstract mixin class _$ApplyFormStateCopyWith<$Res> implements $ApplyFormStateCopyWith<$Res> {
  factory _$ApplyFormStateCopyWith(_ApplyFormState value, $Res Function(_ApplyFormState) _then) = __$ApplyFormStateCopyWithImpl;
@override @useResult
$Res call({
 String ownerUserId, FullNameInput fullName, PhoneInput phone, CountryOption country, CountryCatalog? catalog, String? homeCountryIso, CountryChoices? countryChoices, ApplyCountriesStatus countriesStatus, Selection? selection, bool showErrors, Set<ApplyField> serverFieldErrors
});




}
/// @nodoc
class __$ApplyFormStateCopyWithImpl<$Res>
    implements _$ApplyFormStateCopyWith<$Res> {
  __$ApplyFormStateCopyWithImpl(this._self, this._then);

  final _ApplyFormState _self;
  final $Res Function(_ApplyFormState) _then;

/// Create a copy of ApplyFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownerUserId = null,Object? fullName = null,Object? phone = null,Object? country = null,Object? catalog = freezed,Object? homeCountryIso = freezed,Object? countryChoices = freezed,Object? countriesStatus = null,Object? selection = freezed,Object? showErrors = null,Object? serverFieldErrors = null,}) {
  return _then(_ApplyFormState(
ownerUserId: null == ownerUserId ? _self.ownerUserId : ownerUserId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as FullNameInput,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneInput,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as CountryOption,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,homeCountryIso: freezed == homeCountryIso ? _self.homeCountryIso : homeCountryIso // ignore: cast_nullable_to_non_nullable
as String?,countryChoices: freezed == countryChoices ? _self.countryChoices : countryChoices // ignore: cast_nullable_to_non_nullable
as CountryChoices?,countriesStatus: null == countriesStatus ? _self.countriesStatus : countriesStatus // ignore: cast_nullable_to_non_nullable
as ApplyCountriesStatus,selection: freezed == selection ? _self.selection : selection // ignore: cast_nullable_to_non_nullable
as Selection?,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,serverFieldErrors: null == serverFieldErrors ? _self._serverFieldErrors : serverFieldErrors // ignore: cast_nullable_to_non_nullable
as Set<ApplyField>,
  ));
}


}

// dart format on
