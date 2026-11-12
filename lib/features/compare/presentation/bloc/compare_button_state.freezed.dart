// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'compare_button_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CompareButtonState {

 List<int> get ids; CompareButtonEffect? get effect;
/// Create a copy of CompareButtonState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompareButtonStateCopyWith<CompareButtonState> get copyWith => _$CompareButtonStateCopyWithImpl<CompareButtonState>(this as CompareButtonState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompareButtonState&&const DeepCollectionEquality().equals(other.ids, ids)&&(identical(other.effect, effect) || other.effect == effect));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(ids),effect);

@override
String toString() {
  return 'CompareButtonState(ids: $ids, effect: $effect)';
}


}

/// @nodoc
abstract mixin class $CompareButtonStateCopyWith<$Res>  {
  factory $CompareButtonStateCopyWith(CompareButtonState value, $Res Function(CompareButtonState) _then) = _$CompareButtonStateCopyWithImpl;
@useResult
$Res call({
 List<int> ids, CompareButtonEffect? effect
});




}
/// @nodoc
class _$CompareButtonStateCopyWithImpl<$Res>
    implements $CompareButtonStateCopyWith<$Res> {
  _$CompareButtonStateCopyWithImpl(this._self, this._then);

  final CompareButtonState _self;
  final $Res Function(CompareButtonState) _then;

/// Create a copy of CompareButtonState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ids = null,Object? effect = freezed,}) {
  return _then(_self.copyWith(
ids: null == ids ? _self.ids : ids // ignore: cast_nullable_to_non_nullable
as List<int>,effect: freezed == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as CompareButtonEffect?,
  ));
}

}


/// Adds pattern-matching-related methods to [CompareButtonState].
extension CompareButtonStatePatterns on CompareButtonState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompareButtonState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompareButtonState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompareButtonState value)  $default,){
final _that = this;
switch (_that) {
case _CompareButtonState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompareButtonState value)?  $default,){
final _that = this;
switch (_that) {
case _CompareButtonState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<int> ids,  CompareButtonEffect? effect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompareButtonState() when $default != null:
return $default(_that.ids,_that.effect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<int> ids,  CompareButtonEffect? effect)  $default,) {final _that = this;
switch (_that) {
case _CompareButtonState():
return $default(_that.ids,_that.effect);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<int> ids,  CompareButtonEffect? effect)?  $default,) {final _that = this;
switch (_that) {
case _CompareButtonState() when $default != null:
return $default(_that.ids,_that.effect);case _:
  return null;

}
}

}

/// @nodoc


class _CompareButtonState extends CompareButtonState {
  const _CompareButtonState({final  List<int> ids = const <int>[], this.effect}): _ids = ids,super._();
  

 final  List<int> _ids;
@override@JsonKey() List<int> get ids {
  if (_ids is EqualUnmodifiableListView) return _ids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ids);
}

@override final  CompareButtonEffect? effect;

/// Create a copy of CompareButtonState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompareButtonStateCopyWith<_CompareButtonState> get copyWith => __$CompareButtonStateCopyWithImpl<_CompareButtonState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompareButtonState&&const DeepCollectionEquality().equals(other._ids, _ids)&&(identical(other.effect, effect) || other.effect == effect));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_ids),effect);

@override
String toString() {
  return 'CompareButtonState(ids: $ids, effect: $effect)';
}


}

/// @nodoc
abstract mixin class _$CompareButtonStateCopyWith<$Res> implements $CompareButtonStateCopyWith<$Res> {
  factory _$CompareButtonStateCopyWith(_CompareButtonState value, $Res Function(_CompareButtonState) _then) = __$CompareButtonStateCopyWithImpl;
@override @useResult
$Res call({
 List<int> ids, CompareButtonEffect? effect
});




}
/// @nodoc
class __$CompareButtonStateCopyWithImpl<$Res>
    implements _$CompareButtonStateCopyWith<$Res> {
  __$CompareButtonStateCopyWithImpl(this._self, this._then);

  final _CompareButtonState _self;
  final $Res Function(_CompareButtonState) _then;

/// Create a copy of CompareButtonState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ids = null,Object? effect = freezed,}) {
  return _then(_CompareButtonState(
ids: null == ids ? _self._ids : ids // ignore: cast_nullable_to_non_nullable
as List<int>,effect: freezed == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as CompareButtonEffect?,
  ));
}


}

// dart format on
