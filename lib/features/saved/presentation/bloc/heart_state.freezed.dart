// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'heart_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HeartState {

 bool get saved; bool get enabled; HeartEffect? get effect;
/// Create a copy of HeartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HeartStateCopyWith<HeartState> get copyWith => _$HeartStateCopyWithImpl<HeartState>(this as HeartState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HeartState&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.effect, effect) || other.effect == effect));
}


@override
int get hashCode => Object.hash(runtimeType,saved,enabled,effect);

@override
String toString() {
  return 'HeartState(saved: $saved, enabled: $enabled, effect: $effect)';
}


}

/// @nodoc
abstract mixin class $HeartStateCopyWith<$Res>  {
  factory $HeartStateCopyWith(HeartState value, $Res Function(HeartState) _then) = _$HeartStateCopyWithImpl;
@useResult
$Res call({
 bool saved, bool enabled, HeartEffect? effect
});




}
/// @nodoc
class _$HeartStateCopyWithImpl<$Res>
    implements $HeartStateCopyWith<$Res> {
  _$HeartStateCopyWithImpl(this._self, this._then);

  final HeartState _self;
  final $Res Function(HeartState) _then;

/// Create a copy of HeartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? saved = null,Object? enabled = null,Object? effect = freezed,}) {
  return _then(_self.copyWith(
saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,effect: freezed == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as HeartEffect?,
  ));
}

}


/// Adds pattern-matching-related methods to [HeartState].
extension HeartStatePatterns on HeartState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HeartState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HeartState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HeartState value)  $default,){
final _that = this;
switch (_that) {
case _HeartState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HeartState value)?  $default,){
final _that = this;
switch (_that) {
case _HeartState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool saved,  bool enabled,  HeartEffect? effect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HeartState() when $default != null:
return $default(_that.saved,_that.enabled,_that.effect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool saved,  bool enabled,  HeartEffect? effect)  $default,) {final _that = this;
switch (_that) {
case _HeartState():
return $default(_that.saved,_that.enabled,_that.effect);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool saved,  bool enabled,  HeartEffect? effect)?  $default,) {final _that = this;
switch (_that) {
case _HeartState() when $default != null:
return $default(_that.saved,_that.enabled,_that.effect);case _:
  return null;

}
}

}

/// @nodoc


class _HeartState extends HeartState {
  const _HeartState({this.saved = false, this.enabled = false, this.effect}): super._();
  

@override@JsonKey() final  bool saved;
@override@JsonKey() final  bool enabled;
@override final  HeartEffect? effect;

/// Create a copy of HeartState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HeartStateCopyWith<_HeartState> get copyWith => __$HeartStateCopyWithImpl<_HeartState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HeartState&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.effect, effect) || other.effect == effect));
}


@override
int get hashCode => Object.hash(runtimeType,saved,enabled,effect);

@override
String toString() {
  return 'HeartState(saved: $saved, enabled: $enabled, effect: $effect)';
}


}

/// @nodoc
abstract mixin class _$HeartStateCopyWith<$Res> implements $HeartStateCopyWith<$Res> {
  factory _$HeartStateCopyWith(_HeartState value, $Res Function(_HeartState) _then) = __$HeartStateCopyWithImpl;
@override @useResult
$Res call({
 bool saved, bool enabled, HeartEffect? effect
});




}
/// @nodoc
class __$HeartStateCopyWithImpl<$Res>
    implements _$HeartStateCopyWith<$Res> {
  __$HeartStateCopyWithImpl(this._self, this._then);

  final _HeartState _self;
  final $Res Function(_HeartState) _then;

/// Create a copy of HeartState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? saved = null,Object? enabled = null,Object? effect = freezed,}) {
  return _then(_HeartState(
saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,effect: freezed == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as HeartEffect?,
  ));
}


}

// dart format on
