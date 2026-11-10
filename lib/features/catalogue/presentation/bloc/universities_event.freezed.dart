// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'universities_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UniversitiesEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversitiesEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $UniversitiesEventCopyWith<$Res>  {
$UniversitiesEventCopyWith(UniversitiesEvent _, $Res Function(UniversitiesEvent) __);
}


/// Adds pattern-matching-related methods to [UniversitiesEvent].
extension UniversitiesEventPatterns on UniversitiesEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UniversitiesStarted value)?  started,TResult Function( UniversitiesRefreshed value)?  refreshed,TResult Function( UniversitiesQueryChanged value)?  queryChanged,TResult Function( UniversitiesCleared value)?  cleared,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UniversitiesStarted() when started != null:
return started(_that);case UniversitiesRefreshed() when refreshed != null:
return refreshed(_that);case UniversitiesQueryChanged() when queryChanged != null:
return queryChanged(_that);case UniversitiesCleared() when cleared != null:
return cleared(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UniversitiesStarted value)  started,required TResult Function( UniversitiesRefreshed value)  refreshed,required TResult Function( UniversitiesQueryChanged value)  queryChanged,required TResult Function( UniversitiesCleared value)  cleared,}){
final _that = this;
switch (_that) {
case UniversitiesStarted():
return started(_that);case UniversitiesRefreshed():
return refreshed(_that);case UniversitiesQueryChanged():
return queryChanged(_that);case UniversitiesCleared():
return cleared(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UniversitiesStarted value)?  started,TResult? Function( UniversitiesRefreshed value)?  refreshed,TResult? Function( UniversitiesQueryChanged value)?  queryChanged,TResult? Function( UniversitiesCleared value)?  cleared,}){
final _that = this;
switch (_that) {
case UniversitiesStarted() when started != null:
return started(_that);case UniversitiesRefreshed() when refreshed != null:
return refreshed(_that);case UniversitiesQueryChanged() when queryChanged != null:
return queryChanged(_that);case UniversitiesCleared() when cleared != null:
return cleared(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function( Completer<void>? done)?  refreshed,TResult Function( String text)?  queryChanged,TResult Function()?  cleared,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UniversitiesStarted() when started != null:
return started();case UniversitiesRefreshed() when refreshed != null:
return refreshed(_that.done);case UniversitiesQueryChanged() when queryChanged != null:
return queryChanged(_that.text);case UniversitiesCleared() when cleared != null:
return cleared();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function( Completer<void>? done)  refreshed,required TResult Function( String text)  queryChanged,required TResult Function()  cleared,}) {final _that = this;
switch (_that) {
case UniversitiesStarted():
return started();case UniversitiesRefreshed():
return refreshed(_that.done);case UniversitiesQueryChanged():
return queryChanged(_that.text);case UniversitiesCleared():
return cleared();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function( Completer<void>? done)?  refreshed,TResult? Function( String text)?  queryChanged,TResult? Function()?  cleared,}) {final _that = this;
switch (_that) {
case UniversitiesStarted() when started != null:
return started();case UniversitiesRefreshed() when refreshed != null:
return refreshed(_that.done);case UniversitiesQueryChanged() when queryChanged != null:
return queryChanged(_that.text);case UniversitiesCleared() when cleared != null:
return cleared();case _:
  return null;

}
}

}

/// @nodoc


class UniversitiesStarted extends UniversitiesEvent {
  const UniversitiesStarted(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversitiesStarted);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class UniversitiesRefreshed extends UniversitiesEvent {
  const UniversitiesRefreshed({this.done}): super._();
  

 final  Completer<void>? done;

/// Create a copy of UniversitiesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversitiesRefreshedCopyWith<UniversitiesRefreshed> get copyWith => _$UniversitiesRefreshedCopyWithImpl<UniversitiesRefreshed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversitiesRefreshed&&(identical(other.done, done) || other.done == done));
}


@override
int get hashCode => Object.hash(runtimeType,done);



}

/// @nodoc
abstract mixin class $UniversitiesRefreshedCopyWith<$Res> implements $UniversitiesEventCopyWith<$Res> {
  factory $UniversitiesRefreshedCopyWith(UniversitiesRefreshed value, $Res Function(UniversitiesRefreshed) _then) = _$UniversitiesRefreshedCopyWithImpl;
@useResult
$Res call({
 Completer<void>? done
});




}
/// @nodoc
class _$UniversitiesRefreshedCopyWithImpl<$Res>
    implements $UniversitiesRefreshedCopyWith<$Res> {
  _$UniversitiesRefreshedCopyWithImpl(this._self, this._then);

  final UniversitiesRefreshed _self;
  final $Res Function(UniversitiesRefreshed) _then;

/// Create a copy of UniversitiesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? done = freezed,}) {
  return _then(UniversitiesRefreshed(
done: freezed == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as Completer<void>?,
  ));
}


}

/// @nodoc


class UniversitiesQueryChanged extends UniversitiesEvent {
  const UniversitiesQueryChanged(this.text): super._();
  

 final  String text;

/// Create a copy of UniversitiesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversitiesQueryChangedCopyWith<UniversitiesQueryChanged> get copyWith => _$UniversitiesQueryChangedCopyWithImpl<UniversitiesQueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversitiesQueryChanged&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode => Object.hash(runtimeType,text);



}

/// @nodoc
abstract mixin class $UniversitiesQueryChangedCopyWith<$Res> implements $UniversitiesEventCopyWith<$Res> {
  factory $UniversitiesQueryChangedCopyWith(UniversitiesQueryChanged value, $Res Function(UniversitiesQueryChanged) _then) = _$UniversitiesQueryChangedCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$UniversitiesQueryChangedCopyWithImpl<$Res>
    implements $UniversitiesQueryChangedCopyWith<$Res> {
  _$UniversitiesQueryChangedCopyWithImpl(this._self, this._then);

  final UniversitiesQueryChanged _self;
  final $Res Function(UniversitiesQueryChanged) _then;

/// Create a copy of UniversitiesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(UniversitiesQueryChanged(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UniversitiesCleared extends UniversitiesEvent {
  const UniversitiesCleared(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversitiesCleared);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
