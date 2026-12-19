// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'compare_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CompareState {

 List<ComparedProgramme> get entries; bool get onlyDifferences; List<Level> get levels; CompareEffect? get effect;
/// Create a copy of CompareState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompareStateCopyWith<CompareState> get copyWith => _$CompareStateCopyWithImpl<CompareState>(this as CompareState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompareState&&const DeepCollectionEquality().equals(other.entries, entries)&&(identical(other.onlyDifferences, onlyDifferences) || other.onlyDifferences == onlyDifferences)&&const DeepCollectionEquality().equals(other.levels, levels)&&(identical(other.effect, effect) || other.effect == effect));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(entries),onlyDifferences,const DeepCollectionEquality().hash(levels),effect);

@override
String toString() {
  return 'CompareState(entries: $entries, onlyDifferences: $onlyDifferences, levels: $levels, effect: $effect)';
}


}

/// @nodoc
abstract mixin class $CompareStateCopyWith<$Res>  {
  factory $CompareStateCopyWith(CompareState value, $Res Function(CompareState) _then) = _$CompareStateCopyWithImpl;
@useResult
$Res call({
 List<ComparedProgramme> entries, bool onlyDifferences, List<Level> levels, CompareEffect? effect
});




}
/// @nodoc
class _$CompareStateCopyWithImpl<$Res>
    implements $CompareStateCopyWith<$Res> {
  _$CompareStateCopyWithImpl(this._self, this._then);

  final CompareState _self;
  final $Res Function(CompareState) _then;

/// Create a copy of CompareState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? onlyDifferences = null,Object? levels = null,Object? effect = freezed,}) {
  return _then(_self.copyWith(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<ComparedProgramme>,onlyDifferences: null == onlyDifferences ? _self.onlyDifferences : onlyDifferences // ignore: cast_nullable_to_non_nullable
as bool,levels: null == levels ? _self.levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,effect: freezed == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as CompareEffect?,
  ));
}

}


/// Adds pattern-matching-related methods to [CompareState].
extension CompareStatePatterns on CompareState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompareState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompareState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompareState value)  $default,){
final _that = this;
switch (_that) {
case _CompareState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompareState value)?  $default,){
final _that = this;
switch (_that) {
case _CompareState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ComparedProgramme> entries,  bool onlyDifferences,  List<Level> levels,  CompareEffect? effect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompareState() when $default != null:
return $default(_that.entries,_that.onlyDifferences,_that.levels,_that.effect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ComparedProgramme> entries,  bool onlyDifferences,  List<Level> levels,  CompareEffect? effect)  $default,) {final _that = this;
switch (_that) {
case _CompareState():
return $default(_that.entries,_that.onlyDifferences,_that.levels,_that.effect);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ComparedProgramme> entries,  bool onlyDifferences,  List<Level> levels,  CompareEffect? effect)?  $default,) {final _that = this;
switch (_that) {
case _CompareState() when $default != null:
return $default(_that.entries,_that.onlyDifferences,_that.levels,_that.effect);case _:
  return null;

}
}

}

/// @nodoc


class _CompareState extends CompareState {
  const _CompareState({final  List<ComparedProgramme> entries = const <ComparedProgramme>[], this.onlyDifferences = false, final  List<Level> levels = const <Level>[], this.effect}): _entries = entries,_levels = levels,super._();
  

 final  List<ComparedProgramme> _entries;
@override@JsonKey() List<ComparedProgramme> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override@JsonKey() final  bool onlyDifferences;
 final  List<Level> _levels;
@override@JsonKey() List<Level> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}

@override final  CompareEffect? effect;

/// Create a copy of CompareState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompareStateCopyWith<_CompareState> get copyWith => __$CompareStateCopyWithImpl<_CompareState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompareState&&const DeepCollectionEquality().equals(other._entries, _entries)&&(identical(other.onlyDifferences, onlyDifferences) || other.onlyDifferences == onlyDifferences)&&const DeepCollectionEquality().equals(other._levels, _levels)&&(identical(other.effect, effect) || other.effect == effect));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),onlyDifferences,const DeepCollectionEquality().hash(_levels),effect);

@override
String toString() {
  return 'CompareState(entries: $entries, onlyDifferences: $onlyDifferences, levels: $levels, effect: $effect)';
}


}

/// @nodoc
abstract mixin class _$CompareStateCopyWith<$Res> implements $CompareStateCopyWith<$Res> {
  factory _$CompareStateCopyWith(_CompareState value, $Res Function(_CompareState) _then) = __$CompareStateCopyWithImpl;
@override @useResult
$Res call({
 List<ComparedProgramme> entries, bool onlyDifferences, List<Level> levels, CompareEffect? effect
});




}
/// @nodoc
class __$CompareStateCopyWithImpl<$Res>
    implements _$CompareStateCopyWith<$Res> {
  __$CompareStateCopyWithImpl(this._self, this._then);

  final _CompareState _self;
  final $Res Function(_CompareState) _then;

/// Create a copy of CompareState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? onlyDifferences = null,Object? levels = null,Object? effect = freezed,}) {
  return _then(_CompareState(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<ComparedProgramme>,onlyDifferences: null == onlyDifferences ? _self.onlyDifferences : onlyDifferences // ignore: cast_nullable_to_non_nullable
as bool,levels: null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,effect: freezed == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as CompareEffect?,
  ));
}


}

// dart format on
