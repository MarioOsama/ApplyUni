// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SavedListState {

 SavedListStatus get status; List<SavedProgramme> get programmes; Set<int> get pending; bool get picking; List<int> get picked; bool get comparing; SavedEffect? get effect;
/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedListStateCopyWith<SavedListState> get copyWith => _$SavedListStateCopyWithImpl<SavedListState>(this as SavedListState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedListState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.programmes, programmes)&&const DeepCollectionEquality().equals(other.pending, pending)&&(identical(other.picking, picking) || other.picking == picking)&&const DeepCollectionEquality().equals(other.picked, picked)&&(identical(other.comparing, comparing) || other.comparing == comparing)&&(identical(other.effect, effect) || other.effect == effect));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(programmes),const DeepCollectionEquality().hash(pending),picking,const DeepCollectionEquality().hash(picked),comparing,effect);



}

/// @nodoc
abstract mixin class $SavedListStateCopyWith<$Res>  {
  factory $SavedListStateCopyWith(SavedListState value, $Res Function(SavedListState) _then) = _$SavedListStateCopyWithImpl;
@useResult
$Res call({
 SavedListStatus status, List<SavedProgramme> programmes, Set<int> pending, bool picking, List<int> picked, bool comparing, SavedEffect? effect
});




}
/// @nodoc
class _$SavedListStateCopyWithImpl<$Res>
    implements $SavedListStateCopyWith<$Res> {
  _$SavedListStateCopyWithImpl(this._self, this._then);

  final SavedListState _self;
  final $Res Function(SavedListState) _then;

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? programmes = null,Object? pending = null,Object? picking = null,Object? picked = null,Object? comparing = null,Object? effect = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SavedListStatus,programmes: null == programmes ? _self.programmes : programmes // ignore: cast_nullable_to_non_nullable
as List<SavedProgramme>,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as Set<int>,picking: null == picking ? _self.picking : picking // ignore: cast_nullable_to_non_nullable
as bool,picked: null == picked ? _self.picked : picked // ignore: cast_nullable_to_non_nullable
as List<int>,comparing: null == comparing ? _self.comparing : comparing // ignore: cast_nullable_to_non_nullable
as bool,effect: freezed == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as SavedEffect?,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedListState].
extension SavedListStatePatterns on SavedListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedListState value)  $default,){
final _that = this;
switch (_that) {
case _SavedListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedListState value)?  $default,){
final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SavedListStatus status,  List<SavedProgramme> programmes,  Set<int> pending,  bool picking,  List<int> picked,  bool comparing,  SavedEffect? effect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
return $default(_that.status,_that.programmes,_that.pending,_that.picking,_that.picked,_that.comparing,_that.effect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SavedListStatus status,  List<SavedProgramme> programmes,  Set<int> pending,  bool picking,  List<int> picked,  bool comparing,  SavedEffect? effect)  $default,) {final _that = this;
switch (_that) {
case _SavedListState():
return $default(_that.status,_that.programmes,_that.pending,_that.picking,_that.picked,_that.comparing,_that.effect);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SavedListStatus status,  List<SavedProgramme> programmes,  Set<int> pending,  bool picking,  List<int> picked,  bool comparing,  SavedEffect? effect)?  $default,) {final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
return $default(_that.status,_that.programmes,_that.pending,_that.picking,_that.picked,_that.comparing,_that.effect);case _:
  return null;

}
}

}

/// @nodoc


class _SavedListState extends SavedListState {
  const _SavedListState({this.status = SavedListStatus.loading, final  List<SavedProgramme> programmes = const <SavedProgramme>[], final  Set<int> pending = const <int>{}, this.picking = false, final  List<int> picked = const <int>[], this.comparing = false, this.effect}): _programmes = programmes,_pending = pending,_picked = picked,super._();
  

@override@JsonKey() final  SavedListStatus status;
 final  List<SavedProgramme> _programmes;
@override@JsonKey() List<SavedProgramme> get programmes {
  if (_programmes is EqualUnmodifiableListView) return _programmes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_programmes);
}

 final  Set<int> _pending;
@override@JsonKey() Set<int> get pending {
  if (_pending is EqualUnmodifiableSetView) return _pending;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pending);
}

@override@JsonKey() final  bool picking;
 final  List<int> _picked;
@override@JsonKey() List<int> get picked {
  if (_picked is EqualUnmodifiableListView) return _picked;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_picked);
}

@override@JsonKey() final  bool comparing;
@override final  SavedEffect? effect;

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedListStateCopyWith<_SavedListState> get copyWith => __$SavedListStateCopyWithImpl<_SavedListState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedListState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._programmes, _programmes)&&const DeepCollectionEquality().equals(other._pending, _pending)&&(identical(other.picking, picking) || other.picking == picking)&&const DeepCollectionEquality().equals(other._picked, _picked)&&(identical(other.comparing, comparing) || other.comparing == comparing)&&(identical(other.effect, effect) || other.effect == effect));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_programmes),const DeepCollectionEquality().hash(_pending),picking,const DeepCollectionEquality().hash(_picked),comparing,effect);



}

/// @nodoc
abstract mixin class _$SavedListStateCopyWith<$Res> implements $SavedListStateCopyWith<$Res> {
  factory _$SavedListStateCopyWith(_SavedListState value, $Res Function(_SavedListState) _then) = __$SavedListStateCopyWithImpl;
@override @useResult
$Res call({
 SavedListStatus status, List<SavedProgramme> programmes, Set<int> pending, bool picking, List<int> picked, bool comparing, SavedEffect? effect
});




}
/// @nodoc
class __$SavedListStateCopyWithImpl<$Res>
    implements _$SavedListStateCopyWith<$Res> {
  __$SavedListStateCopyWithImpl(this._self, this._then);

  final _SavedListState _self;
  final $Res Function(_SavedListState) _then;

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? programmes = null,Object? pending = null,Object? picking = null,Object? picked = null,Object? comparing = null,Object? effect = freezed,}) {
  return _then(_SavedListState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SavedListStatus,programmes: null == programmes ? _self._programmes : programmes // ignore: cast_nullable_to_non_nullable
as List<SavedProgramme>,pending: null == pending ? _self._pending : pending // ignore: cast_nullable_to_non_nullable
as Set<int>,picking: null == picking ? _self.picking : picking // ignore: cast_nullable_to_non_nullable
as bool,picked: null == picked ? _self._picked : picked // ignore: cast_nullable_to_non_nullable
as List<int>,comparing: null == comparing ? _self.comparing : comparing // ignore: cast_nullable_to_non_nullable
as bool,effect: freezed == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as SavedEffect?,
  ));
}


}

// dart format on
