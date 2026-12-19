// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'programme_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProgrammeDetailsState {

 CatalogueStatus get status; Programme? get programme; University? get university; List<Level> get levels; List<Field> get fields; Failure? get failure; Failure? get refreshFailure;
/// Create a copy of ProgrammeDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgrammeDetailsStateCopyWith<ProgrammeDetailsState> get copyWith => _$ProgrammeDetailsStateCopyWithImpl<ProgrammeDetailsState>(this as ProgrammeDetailsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgrammeDetailsState&&(identical(other.status, status) || other.status == status)&&(identical(other.programme, programme) || other.programme == programme)&&(identical(other.university, university) || other.university == university)&&const DeepCollectionEquality().equals(other.levels, levels)&&const DeepCollectionEquality().equals(other.fields, fields)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,programme,university,const DeepCollectionEquality().hash(levels),const DeepCollectionEquality().hash(fields),failure,refreshFailure);

@override
String toString() {
  return 'ProgrammeDetailsState(status: $status, programme: $programme, university: $university, levels: $levels, fields: $fields, failure: $failure, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class $ProgrammeDetailsStateCopyWith<$Res>  {
  factory $ProgrammeDetailsStateCopyWith(ProgrammeDetailsState value, $Res Function(ProgrammeDetailsState) _then) = _$ProgrammeDetailsStateCopyWithImpl;
@useResult
$Res call({
 CatalogueStatus status, Programme? programme, University? university, List<Level> levels, List<Field> fields, Failure? failure, Failure? refreshFailure
});


$FailureCopyWith<$Res>? get failure;$FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class _$ProgrammeDetailsStateCopyWithImpl<$Res>
    implements $ProgrammeDetailsStateCopyWith<$Res> {
  _$ProgrammeDetailsStateCopyWithImpl(this._self, this._then);

  final ProgrammeDetailsState _self;
  final $Res Function(ProgrammeDetailsState) _then;

/// Create a copy of ProgrammeDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? programme = freezed,Object? university = freezed,Object? levels = null,Object? fields = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,programme: freezed == programme ? _self.programme : programme // ignore: cast_nullable_to_non_nullable
as Programme?,university: freezed == university ? _self.university : university // ignore: cast_nullable_to_non_nullable
as University?,levels: null == levels ? _self.levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<Field>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of ProgrammeDetailsState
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
}/// Create a copy of ProgrammeDetailsState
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


/// Adds pattern-matching-related methods to [ProgrammeDetailsState].
extension ProgrammeDetailsStatePatterns on ProgrammeDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgrammeDetailsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgrammeDetailsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgrammeDetailsState value)  $default,){
final _that = this;
switch (_that) {
case _ProgrammeDetailsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgrammeDetailsState value)?  $default,){
final _that = this;
switch (_that) {
case _ProgrammeDetailsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogueStatus status,  Programme? programme,  University? university,  List<Level> levels,  List<Field> fields,  Failure? failure,  Failure? refreshFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgrammeDetailsState() when $default != null:
return $default(_that.status,_that.programme,_that.university,_that.levels,_that.fields,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogueStatus status,  Programme? programme,  University? university,  List<Level> levels,  List<Field> fields,  Failure? failure,  Failure? refreshFailure)  $default,) {final _that = this;
switch (_that) {
case _ProgrammeDetailsState():
return $default(_that.status,_that.programme,_that.university,_that.levels,_that.fields,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogueStatus status,  Programme? programme,  University? university,  List<Level> levels,  List<Field> fields,  Failure? failure,  Failure? refreshFailure)?  $default,) {final _that = this;
switch (_that) {
case _ProgrammeDetailsState() when $default != null:
return $default(_that.status,_that.programme,_that.university,_that.levels,_that.fields,_that.failure,_that.refreshFailure);case _:
  return null;

}
}

}

/// @nodoc


class _ProgrammeDetailsState implements ProgrammeDetailsState {
  const _ProgrammeDetailsState({this.status = CatalogueStatus.loading, this.programme, this.university, final  List<Level> levels = const <Level>[], final  List<Field> fields = const <Field>[], this.failure, this.refreshFailure}): _levels = levels,_fields = fields;
  

@override@JsonKey() final  CatalogueStatus status;
@override final  Programme? programme;
@override final  University? university;
 final  List<Level> _levels;
@override@JsonKey() List<Level> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}

 final  List<Field> _fields;
@override@JsonKey() List<Field> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}

@override final  Failure? failure;
@override final  Failure? refreshFailure;

/// Create a copy of ProgrammeDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgrammeDetailsStateCopyWith<_ProgrammeDetailsState> get copyWith => __$ProgrammeDetailsStateCopyWithImpl<_ProgrammeDetailsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgrammeDetailsState&&(identical(other.status, status) || other.status == status)&&(identical(other.programme, programme) || other.programme == programme)&&(identical(other.university, university) || other.university == university)&&const DeepCollectionEquality().equals(other._levels, _levels)&&const DeepCollectionEquality().equals(other._fields, _fields)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,programme,university,const DeepCollectionEquality().hash(_levels),const DeepCollectionEquality().hash(_fields),failure,refreshFailure);

@override
String toString() {
  return 'ProgrammeDetailsState(status: $status, programme: $programme, university: $university, levels: $levels, fields: $fields, failure: $failure, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class _$ProgrammeDetailsStateCopyWith<$Res> implements $ProgrammeDetailsStateCopyWith<$Res> {
  factory _$ProgrammeDetailsStateCopyWith(_ProgrammeDetailsState value, $Res Function(_ProgrammeDetailsState) _then) = __$ProgrammeDetailsStateCopyWithImpl;
@override @useResult
$Res call({
 CatalogueStatus status, Programme? programme, University? university, List<Level> levels, List<Field> fields, Failure? failure, Failure? refreshFailure
});


@override $FailureCopyWith<$Res>? get failure;@override $FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class __$ProgrammeDetailsStateCopyWithImpl<$Res>
    implements _$ProgrammeDetailsStateCopyWith<$Res> {
  __$ProgrammeDetailsStateCopyWithImpl(this._self, this._then);

  final _ProgrammeDetailsState _self;
  final $Res Function(_ProgrammeDetailsState) _then;

/// Create a copy of ProgrammeDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? programme = freezed,Object? university = freezed,Object? levels = null,Object? fields = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_ProgrammeDetailsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,programme: freezed == programme ? _self.programme : programme // ignore: cast_nullable_to_non_nullable
as Programme?,university: freezed == university ? _self.university : university // ignore: cast_nullable_to_non_nullable
as University?,levels: null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<Field>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of ProgrammeDetailsState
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
}/// Create a copy of ProgrammeDetailsState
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
