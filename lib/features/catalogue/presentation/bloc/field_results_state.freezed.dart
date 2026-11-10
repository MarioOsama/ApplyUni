// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'field_results_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FieldResultsState {

 CatalogueStatus get status; Field? get field; List<Level> get levels; int? get levelId; FieldResults? get results; Set<int> get expanded; Failure? get failure; Failure? get refreshFailure;
/// Create a copy of FieldResultsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldResultsStateCopyWith<FieldResultsState> get copyWith => _$FieldResultsStateCopyWithImpl<FieldResultsState>(this as FieldResultsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldResultsState&&(identical(other.status, status) || other.status == status)&&(identical(other.field, field) || other.field == field)&&const DeepCollectionEquality().equals(other.levels, levels)&&(identical(other.levelId, levelId) || other.levelId == levelId)&&(identical(other.results, results) || other.results == results)&&const DeepCollectionEquality().equals(other.expanded, expanded)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,field,const DeepCollectionEquality().hash(levels),levelId,results,const DeepCollectionEquality().hash(expanded),failure,refreshFailure);

@override
String toString() {
  return 'FieldResultsState(status: $status, field: $field, levels: $levels, levelId: $levelId, results: $results, expanded: $expanded, failure: $failure, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class $FieldResultsStateCopyWith<$Res>  {
  factory $FieldResultsStateCopyWith(FieldResultsState value, $Res Function(FieldResultsState) _then) = _$FieldResultsStateCopyWithImpl;
@useResult
$Res call({
 CatalogueStatus status, Field? field, List<Level> levels, int? levelId, FieldResults? results, Set<int> expanded, Failure? failure, Failure? refreshFailure
});


$FailureCopyWith<$Res>? get failure;$FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class _$FieldResultsStateCopyWithImpl<$Res>
    implements $FieldResultsStateCopyWith<$Res> {
  _$FieldResultsStateCopyWithImpl(this._self, this._then);

  final FieldResultsState _self;
  final $Res Function(FieldResultsState) _then;

/// Create a copy of FieldResultsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? field = freezed,Object? levels = null,Object? levelId = freezed,Object? results = freezed,Object? expanded = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,field: freezed == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as Field?,levels: null == levels ? _self.levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,levelId: freezed == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int?,results: freezed == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as FieldResults?,expanded: null == expanded ? _self.expanded : expanded // ignore: cast_nullable_to_non_nullable
as Set<int>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of FieldResultsState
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
}/// Create a copy of FieldResultsState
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


/// Adds pattern-matching-related methods to [FieldResultsState].
extension FieldResultsStatePatterns on FieldResultsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FieldResultsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FieldResultsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FieldResultsState value)  $default,){
final _that = this;
switch (_that) {
case _FieldResultsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FieldResultsState value)?  $default,){
final _that = this;
switch (_that) {
case _FieldResultsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogueStatus status,  Field? field,  List<Level> levels,  int? levelId,  FieldResults? results,  Set<int> expanded,  Failure? failure,  Failure? refreshFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FieldResultsState() when $default != null:
return $default(_that.status,_that.field,_that.levels,_that.levelId,_that.results,_that.expanded,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogueStatus status,  Field? field,  List<Level> levels,  int? levelId,  FieldResults? results,  Set<int> expanded,  Failure? failure,  Failure? refreshFailure)  $default,) {final _that = this;
switch (_that) {
case _FieldResultsState():
return $default(_that.status,_that.field,_that.levels,_that.levelId,_that.results,_that.expanded,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogueStatus status,  Field? field,  List<Level> levels,  int? levelId,  FieldResults? results,  Set<int> expanded,  Failure? failure,  Failure? refreshFailure)?  $default,) {final _that = this;
switch (_that) {
case _FieldResultsState() when $default != null:
return $default(_that.status,_that.field,_that.levels,_that.levelId,_that.results,_that.expanded,_that.failure,_that.refreshFailure);case _:
  return null;

}
}

}

/// @nodoc


class _FieldResultsState implements FieldResultsState {
  const _FieldResultsState({this.status = CatalogueStatus.loading, this.field, final  List<Level> levels = const <Level>[], this.levelId, this.results, final  Set<int> expanded = const <int>{}, this.failure, this.refreshFailure}): _levels = levels,_expanded = expanded;
  

@override@JsonKey() final  CatalogueStatus status;
@override final  Field? field;
 final  List<Level> _levels;
@override@JsonKey() List<Level> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}

@override final  int? levelId;
@override final  FieldResults? results;
 final  Set<int> _expanded;
@override@JsonKey() Set<int> get expanded {
  if (_expanded is EqualUnmodifiableSetView) return _expanded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_expanded);
}

@override final  Failure? failure;
@override final  Failure? refreshFailure;

/// Create a copy of FieldResultsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldResultsStateCopyWith<_FieldResultsState> get copyWith => __$FieldResultsStateCopyWithImpl<_FieldResultsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldResultsState&&(identical(other.status, status) || other.status == status)&&(identical(other.field, field) || other.field == field)&&const DeepCollectionEquality().equals(other._levels, _levels)&&(identical(other.levelId, levelId) || other.levelId == levelId)&&(identical(other.results, results) || other.results == results)&&const DeepCollectionEquality().equals(other._expanded, _expanded)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,field,const DeepCollectionEquality().hash(_levels),levelId,results,const DeepCollectionEquality().hash(_expanded),failure,refreshFailure);

@override
String toString() {
  return 'FieldResultsState(status: $status, field: $field, levels: $levels, levelId: $levelId, results: $results, expanded: $expanded, failure: $failure, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class _$FieldResultsStateCopyWith<$Res> implements $FieldResultsStateCopyWith<$Res> {
  factory _$FieldResultsStateCopyWith(_FieldResultsState value, $Res Function(_FieldResultsState) _then) = __$FieldResultsStateCopyWithImpl;
@override @useResult
$Res call({
 CatalogueStatus status, Field? field, List<Level> levels, int? levelId, FieldResults? results, Set<int> expanded, Failure? failure, Failure? refreshFailure
});


@override $FailureCopyWith<$Res>? get failure;@override $FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class __$FieldResultsStateCopyWithImpl<$Res>
    implements _$FieldResultsStateCopyWith<$Res> {
  __$FieldResultsStateCopyWithImpl(this._self, this._then);

  final _FieldResultsState _self;
  final $Res Function(_FieldResultsState) _then;

/// Create a copy of FieldResultsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? field = freezed,Object? levels = null,Object? levelId = freezed,Object? results = freezed,Object? expanded = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_FieldResultsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,field: freezed == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as Field?,levels: null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,levelId: freezed == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int?,results: freezed == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as FieldResults?,expanded: null == expanded ? _self._expanded : expanded // ignore: cast_nullable_to_non_nullable
as Set<int>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of FieldResultsState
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
}/// Create a copy of FieldResultsState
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
