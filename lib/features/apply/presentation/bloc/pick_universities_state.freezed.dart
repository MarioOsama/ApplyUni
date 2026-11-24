// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pick_universities_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PickUniversitiesState {

 PickUniversitiesStatus get status; Programme? get subject; int? get startUniversityId; List<Offering> get offerings; Set<int> get picked; bool get showAll; Failure? get failure;
/// Create a copy of PickUniversitiesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickUniversitiesStateCopyWith<PickUniversitiesState> get copyWith => _$PickUniversitiesStateCopyWithImpl<PickUniversitiesState>(this as PickUniversitiesState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PickUniversitiesState&&(identical(other.status, status) || other.status == status)&&(identical(other.subject, subject) || other.subject == subject)&&(identical(other.startUniversityId, startUniversityId) || other.startUniversityId == startUniversityId)&&const DeepCollectionEquality().equals(other.offerings, offerings)&&const DeepCollectionEquality().equals(other.picked, picked)&&(identical(other.showAll, showAll) || other.showAll == showAll)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,status,subject,startUniversityId,const DeepCollectionEquality().hash(offerings),const DeepCollectionEquality().hash(picked),showAll,failure);

@override
String toString() {
  return 'PickUniversitiesState(status: $status, subject: $subject, startUniversityId: $startUniversityId, offerings: $offerings, picked: $picked, showAll: $showAll, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PickUniversitiesStateCopyWith<$Res>  {
  factory $PickUniversitiesStateCopyWith(PickUniversitiesState value, $Res Function(PickUniversitiesState) _then) = _$PickUniversitiesStateCopyWithImpl;
@useResult
$Res call({
 PickUniversitiesStatus status, Programme? subject, int? startUniversityId, List<Offering> offerings, Set<int> picked, bool showAll, Failure? failure
});


$FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$PickUniversitiesStateCopyWithImpl<$Res>
    implements $PickUniversitiesStateCopyWith<$Res> {
  _$PickUniversitiesStateCopyWithImpl(this._self, this._then);

  final PickUniversitiesState _self;
  final $Res Function(PickUniversitiesState) _then;

/// Create a copy of PickUniversitiesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? subject = freezed,Object? startUniversityId = freezed,Object? offerings = null,Object? picked = null,Object? showAll = null,Object? failure = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PickUniversitiesStatus,subject: freezed == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as Programme?,startUniversityId: freezed == startUniversityId ? _self.startUniversityId : startUniversityId // ignore: cast_nullable_to_non_nullable
as int?,offerings: null == offerings ? _self.offerings : offerings // ignore: cast_nullable_to_non_nullable
as List<Offering>,picked: null == picked ? _self.picked : picked // ignore: cast_nullable_to_non_nullable
as Set<int>,showAll: null == showAll ? _self.showAll : showAll // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of PickUniversitiesState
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
}
}


/// Adds pattern-matching-related methods to [PickUniversitiesState].
extension PickUniversitiesStatePatterns on PickUniversitiesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PickUniversitiesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickUniversitiesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PickUniversitiesState value)  $default,){
final _that = this;
switch (_that) {
case _PickUniversitiesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PickUniversitiesState value)?  $default,){
final _that = this;
switch (_that) {
case _PickUniversitiesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PickUniversitiesStatus status,  Programme? subject,  int? startUniversityId,  List<Offering> offerings,  Set<int> picked,  bool showAll,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickUniversitiesState() when $default != null:
return $default(_that.status,_that.subject,_that.startUniversityId,_that.offerings,_that.picked,_that.showAll,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PickUniversitiesStatus status,  Programme? subject,  int? startUniversityId,  List<Offering> offerings,  Set<int> picked,  bool showAll,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _PickUniversitiesState():
return $default(_that.status,_that.subject,_that.startUniversityId,_that.offerings,_that.picked,_that.showAll,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PickUniversitiesStatus status,  Programme? subject,  int? startUniversityId,  List<Offering> offerings,  Set<int> picked,  bool showAll,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _PickUniversitiesState() when $default != null:
return $default(_that.status,_that.subject,_that.startUniversityId,_that.offerings,_that.picked,_that.showAll,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _PickUniversitiesState extends PickUniversitiesState {
  const _PickUniversitiesState({this.status = PickUniversitiesStatus.loading, this.subject, this.startUniversityId, final  List<Offering> offerings = const <Offering>[], final  Set<int> picked = const <int>{}, this.showAll = false, this.failure}): _offerings = offerings,_picked = picked,super._();
  

@override@JsonKey() final  PickUniversitiesStatus status;
@override final  Programme? subject;
@override final  int? startUniversityId;
 final  List<Offering> _offerings;
@override@JsonKey() List<Offering> get offerings {
  if (_offerings is EqualUnmodifiableListView) return _offerings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_offerings);
}

 final  Set<int> _picked;
@override@JsonKey() Set<int> get picked {
  if (_picked is EqualUnmodifiableSetView) return _picked;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_picked);
}

@override@JsonKey() final  bool showAll;
@override final  Failure? failure;

/// Create a copy of PickUniversitiesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickUniversitiesStateCopyWith<_PickUniversitiesState> get copyWith => __$PickUniversitiesStateCopyWithImpl<_PickUniversitiesState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickUniversitiesState&&(identical(other.status, status) || other.status == status)&&(identical(other.subject, subject) || other.subject == subject)&&(identical(other.startUniversityId, startUniversityId) || other.startUniversityId == startUniversityId)&&const DeepCollectionEquality().equals(other._offerings, _offerings)&&const DeepCollectionEquality().equals(other._picked, _picked)&&(identical(other.showAll, showAll) || other.showAll == showAll)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,status,subject,startUniversityId,const DeepCollectionEquality().hash(_offerings),const DeepCollectionEquality().hash(_picked),showAll,failure);

@override
String toString() {
  return 'PickUniversitiesState(status: $status, subject: $subject, startUniversityId: $startUniversityId, offerings: $offerings, picked: $picked, showAll: $showAll, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$PickUniversitiesStateCopyWith<$Res> implements $PickUniversitiesStateCopyWith<$Res> {
  factory _$PickUniversitiesStateCopyWith(_PickUniversitiesState value, $Res Function(_PickUniversitiesState) _then) = __$PickUniversitiesStateCopyWithImpl;
@override @useResult
$Res call({
 PickUniversitiesStatus status, Programme? subject, int? startUniversityId, List<Offering> offerings, Set<int> picked, bool showAll, Failure? failure
});


@override $FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$PickUniversitiesStateCopyWithImpl<$Res>
    implements _$PickUniversitiesStateCopyWith<$Res> {
  __$PickUniversitiesStateCopyWithImpl(this._self, this._then);

  final _PickUniversitiesState _self;
  final $Res Function(_PickUniversitiesState) _then;

/// Create a copy of PickUniversitiesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? subject = freezed,Object? startUniversityId = freezed,Object? offerings = null,Object? picked = null,Object? showAll = null,Object? failure = freezed,}) {
  return _then(_PickUniversitiesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PickUniversitiesStatus,subject: freezed == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as Programme?,startUniversityId: freezed == startUniversityId ? _self.startUniversityId : startUniversityId // ignore: cast_nullable_to_non_nullable
as int?,offerings: null == offerings ? _self._offerings : offerings // ignore: cast_nullable_to_non_nullable
as List<Offering>,picked: null == picked ? _self._picked : picked // ignore: cast_nullable_to_non_nullable
as Set<int>,showAll: null == showAll ? _self.showAll : showAll // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of PickUniversitiesState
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
}
}

// dart format on
