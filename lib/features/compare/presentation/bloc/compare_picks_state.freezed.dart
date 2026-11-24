// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'compare_picks_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ComparePicksState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComparePicksState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ComparePicksState()';
}


}

/// @nodoc
class $ComparePicksStateCopyWith<$Res>  {
$ComparePicksStateCopyWith(ComparePicksState _, $Res Function(ComparePicksState) __);
}


/// Adds pattern-matching-related methods to [ComparePicksState].
extension ComparePicksStatePatterns on ComparePicksState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ComparePicksIdle value)?  idle,TResult Function( ComparePicksRunning value)?  running,TResult Function( ComparePicksReplaced value)?  replaced,TResult Function( ComparePicksFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ComparePicksIdle() when idle != null:
return idle(_that);case ComparePicksRunning() when running != null:
return running(_that);case ComparePicksReplaced() when replaced != null:
return replaced(_that);case ComparePicksFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ComparePicksIdle value)  idle,required TResult Function( ComparePicksRunning value)  running,required TResult Function( ComparePicksReplaced value)  replaced,required TResult Function( ComparePicksFailed value)  failed,}){
final _that = this;
switch (_that) {
case ComparePicksIdle():
return idle(_that);case ComparePicksRunning():
return running(_that);case ComparePicksReplaced():
return replaced(_that);case ComparePicksFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ComparePicksIdle value)?  idle,TResult? Function( ComparePicksRunning value)?  running,TResult? Function( ComparePicksReplaced value)?  replaced,TResult? Function( ComparePicksFailed value)?  failed,}){
final _that = this;
switch (_that) {
case ComparePicksIdle() when idle != null:
return idle(_that);case ComparePicksRunning() when running != null:
return running(_that);case ComparePicksReplaced() when replaced != null:
return replaced(_that);case ComparePicksFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  running,TResult Function( ReplaceOutcome outcome)?  replaced,TResult Function( Failure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ComparePicksIdle() when idle != null:
return idle();case ComparePicksRunning() when running != null:
return running();case ComparePicksReplaced() when replaced != null:
return replaced(_that.outcome);case ComparePicksFailed() when failed != null:
return failed(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  running,required TResult Function( ReplaceOutcome outcome)  replaced,required TResult Function( Failure failure)  failed,}) {final _that = this;
switch (_that) {
case ComparePicksIdle():
return idle();case ComparePicksRunning():
return running();case ComparePicksReplaced():
return replaced(_that.outcome);case ComparePicksFailed():
return failed(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  running,TResult? Function( ReplaceOutcome outcome)?  replaced,TResult? Function( Failure failure)?  failed,}) {final _that = this;
switch (_that) {
case ComparePicksIdle() when idle != null:
return idle();case ComparePicksRunning() when running != null:
return running();case ComparePicksReplaced() when replaced != null:
return replaced(_that.outcome);case ComparePicksFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ComparePicksIdle implements ComparePicksState {
  const ComparePicksIdle();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComparePicksIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ComparePicksState.idle()';
}


}




/// @nodoc


class ComparePicksRunning implements ComparePicksState {
  const ComparePicksRunning();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComparePicksRunning);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ComparePicksState.running()';
}


}




/// @nodoc


class ComparePicksReplaced implements ComparePicksState {
  const ComparePicksReplaced(this.outcome);
  

 final  ReplaceOutcome outcome;

/// Create a copy of ComparePicksState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComparePicksReplacedCopyWith<ComparePicksReplaced> get copyWith => _$ComparePicksReplacedCopyWithImpl<ComparePicksReplaced>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComparePicksReplaced&&(identical(other.outcome, outcome) || other.outcome == outcome));
}


@override
int get hashCode => Object.hash(runtimeType,outcome);

@override
String toString() {
  return 'ComparePicksState.replaced(outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class $ComparePicksReplacedCopyWith<$Res> implements $ComparePicksStateCopyWith<$Res> {
  factory $ComparePicksReplacedCopyWith(ComparePicksReplaced value, $Res Function(ComparePicksReplaced) _then) = _$ComparePicksReplacedCopyWithImpl;
@useResult
$Res call({
 ReplaceOutcome outcome
});




}
/// @nodoc
class _$ComparePicksReplacedCopyWithImpl<$Res>
    implements $ComparePicksReplacedCopyWith<$Res> {
  _$ComparePicksReplacedCopyWithImpl(this._self, this._then);

  final ComparePicksReplaced _self;
  final $Res Function(ComparePicksReplaced) _then;

/// Create a copy of ComparePicksState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? outcome = null,}) {
  return _then(ComparePicksReplaced(
null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as ReplaceOutcome,
  ));
}


}

/// @nodoc


class ComparePicksFailed implements ComparePicksState {
  const ComparePicksFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of ComparePicksState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComparePicksFailedCopyWith<ComparePicksFailed> get copyWith => _$ComparePicksFailedCopyWithImpl<ComparePicksFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComparePicksFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'ComparePicksState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ComparePicksFailedCopyWith<$Res> implements $ComparePicksStateCopyWith<$Res> {
  factory $ComparePicksFailedCopyWith(ComparePicksFailed value, $Res Function(ComparePicksFailed) _then) = _$ComparePicksFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$ComparePicksFailedCopyWithImpl<$Res>
    implements $ComparePicksFailedCopyWith<$Res> {
  _$ComparePicksFailedCopyWithImpl(this._self, this._then);

  final ComparePicksFailed _self;
  final $Res Function(ComparePicksFailed) _then;

/// Create a copy of ComparePicksState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ComparePicksFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of ComparePicksState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
