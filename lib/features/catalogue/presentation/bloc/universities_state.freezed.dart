// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'universities_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UniversitiesState {

 CatalogueStatus get status; List<University> get all; String get query; List<University> get matches; List<University> get others; Failure? get failure; Failure? get refreshFailure;
/// Create a copy of UniversitiesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversitiesStateCopyWith<UniversitiesState> get copyWith => _$UniversitiesStateCopyWithImpl<UniversitiesState>(this as UniversitiesState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversitiesState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.all, all)&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.matches, matches)&&const DeepCollectionEquality().equals(other.others, others)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(all),query,const DeepCollectionEquality().hash(matches),const DeepCollectionEquality().hash(others),failure,refreshFailure);



}

/// @nodoc
abstract mixin class $UniversitiesStateCopyWith<$Res>  {
  factory $UniversitiesStateCopyWith(UniversitiesState value, $Res Function(UniversitiesState) _then) = _$UniversitiesStateCopyWithImpl;
@useResult
$Res call({
 CatalogueStatus status, List<University> all, String query, List<University> matches, List<University> others, Failure? failure, Failure? refreshFailure
});


$FailureCopyWith<$Res>? get failure;$FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class _$UniversitiesStateCopyWithImpl<$Res>
    implements $UniversitiesStateCopyWith<$Res> {
  _$UniversitiesStateCopyWithImpl(this._self, this._then);

  final UniversitiesState _self;
  final $Res Function(UniversitiesState) _then;

/// Create a copy of UniversitiesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? all = null,Object? query = null,Object? matches = null,Object? others = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,all: null == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as List<University>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,matches: null == matches ? _self.matches : matches // ignore: cast_nullable_to_non_nullable
as List<University>,others: null == others ? _self.others : others // ignore: cast_nullable_to_non_nullable
as List<University>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of UniversitiesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}/// Create a copy of UniversitiesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get refreshFailure {
    if (_self.refreshFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.refreshFailure!, (value) {
    return _then(_self.copyWith(refreshFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [UniversitiesState].
extension UniversitiesStatePatterns on UniversitiesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UniversitiesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UniversitiesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UniversitiesState value)  $default,){
final _that = this;
switch (_that) {
case _UniversitiesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UniversitiesState value)?  $default,){
final _that = this;
switch (_that) {
case _UniversitiesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogueStatus status,  List<University> all,  String query,  List<University> matches,  List<University> others,  Failure? failure,  Failure? refreshFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UniversitiesState() when $default != null:
return $default(_that.status,_that.all,_that.query,_that.matches,_that.others,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogueStatus status,  List<University> all,  String query,  List<University> matches,  List<University> others,  Failure? failure,  Failure? refreshFailure)  $default,) {final _that = this;
switch (_that) {
case _UniversitiesState():
return $default(_that.status,_that.all,_that.query,_that.matches,_that.others,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogueStatus status,  List<University> all,  String query,  List<University> matches,  List<University> others,  Failure? failure,  Failure? refreshFailure)?  $default,) {final _that = this;
switch (_that) {
case _UniversitiesState() when $default != null:
return $default(_that.status,_that.all,_that.query,_that.matches,_that.others,_that.failure,_that.refreshFailure);case _:
  return null;

}
}

}

/// @nodoc


class _UniversitiesState extends UniversitiesState {
  const _UniversitiesState({this.status = CatalogueStatus.loading, final  List<University> all = const <University>[], this.query = '', final  List<University> matches = const <University>[], final  List<University> others = const <University>[], this.failure, this.refreshFailure}): _all = all,_matches = matches,_others = others,super._();
  

@override@JsonKey() final  CatalogueStatus status;
 final  List<University> _all;
@override@JsonKey() List<University> get all {
  if (_all is EqualUnmodifiableListView) return _all;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_all);
}

@override@JsonKey() final  String query;
 final  List<University> _matches;
@override@JsonKey() List<University> get matches {
  if (_matches is EqualUnmodifiableListView) return _matches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_matches);
}

 final  List<University> _others;
@override@JsonKey() List<University> get others {
  if (_others is EqualUnmodifiableListView) return _others;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_others);
}

@override final  Failure? failure;
@override final  Failure? refreshFailure;

/// Create a copy of UniversitiesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UniversitiesStateCopyWith<_UniversitiesState> get copyWith => __$UniversitiesStateCopyWithImpl<_UniversitiesState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UniversitiesState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._all, _all)&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other._matches, _matches)&&const DeepCollectionEquality().equals(other._others, _others)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_all),query,const DeepCollectionEquality().hash(_matches),const DeepCollectionEquality().hash(_others),failure,refreshFailure);



}

/// @nodoc
abstract mixin class _$UniversitiesStateCopyWith<$Res> implements $UniversitiesStateCopyWith<$Res> {
  factory _$UniversitiesStateCopyWith(_UniversitiesState value, $Res Function(_UniversitiesState) _then) = __$UniversitiesStateCopyWithImpl;
@override @useResult
$Res call({
 CatalogueStatus status, List<University> all, String query, List<University> matches, List<University> others, Failure? failure, Failure? refreshFailure
});


@override $FailureCopyWith<$Res>? get failure;@override $FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class __$UniversitiesStateCopyWithImpl<$Res>
    implements _$UniversitiesStateCopyWith<$Res> {
  __$UniversitiesStateCopyWithImpl(this._self, this._then);

  final _UniversitiesState _self;
  final $Res Function(_UniversitiesState) _then;

/// Create a copy of UniversitiesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? all = null,Object? query = null,Object? matches = null,Object? others = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_UniversitiesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,all: null == all ? _self._all : all // ignore: cast_nullable_to_non_nullable
as List<University>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,matches: null == matches ? _self._matches : matches // ignore: cast_nullable_to_non_nullable
as List<University>,others: null == others ? _self._others : others // ignore: cast_nullable_to_non_nullable
as List<University>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of UniversitiesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}/// Create a copy of UniversitiesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get refreshFailure {
    if (_self.refreshFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.refreshFailure!, (value) {
    return _then(_self.copyWith(refreshFailure: value));
  });
}
}

// dart format on
