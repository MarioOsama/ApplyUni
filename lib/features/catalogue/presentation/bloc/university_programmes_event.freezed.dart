// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'university_programmes_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UniversityProgrammesEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityProgrammesEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UniversityProgrammesEvent()';
}


}

/// @nodoc
class $UniversityProgrammesEventCopyWith<$Res>  {
$UniversityProgrammesEventCopyWith(UniversityProgrammesEvent _, $Res Function(UniversityProgrammesEvent) __);
}


/// Adds pattern-matching-related methods to [UniversityProgrammesEvent].
extension UniversityProgrammesEventPatterns on UniversityProgrammesEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UniversityProgrammesStarted value)?  started,TResult Function( UniversityProgrammesLevelChanged value)?  levelChanged,TResult Function( UniversityProgrammesNextPageRequested value)?  nextPageRequested,TResult Function( UniversityProgrammesRetried value)?  retried,TResult Function( UniversityProgrammesRefreshed value)?  refreshed,TResult Function( UniversityProgrammesLevelsLoaded value)?  levelsLoaded,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UniversityProgrammesStarted() when started != null:
return started(_that);case UniversityProgrammesLevelChanged() when levelChanged != null:
return levelChanged(_that);case UniversityProgrammesNextPageRequested() when nextPageRequested != null:
return nextPageRequested(_that);case UniversityProgrammesRetried() when retried != null:
return retried(_that);case UniversityProgrammesRefreshed() when refreshed != null:
return refreshed(_that);case UniversityProgrammesLevelsLoaded() when levelsLoaded != null:
return levelsLoaded(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UniversityProgrammesStarted value)  started,required TResult Function( UniversityProgrammesLevelChanged value)  levelChanged,required TResult Function( UniversityProgrammesNextPageRequested value)  nextPageRequested,required TResult Function( UniversityProgrammesRetried value)  retried,required TResult Function( UniversityProgrammesRefreshed value)  refreshed,required TResult Function( UniversityProgrammesLevelsLoaded value)  levelsLoaded,}){
final _that = this;
switch (_that) {
case UniversityProgrammesStarted():
return started(_that);case UniversityProgrammesLevelChanged():
return levelChanged(_that);case UniversityProgrammesNextPageRequested():
return nextPageRequested(_that);case UniversityProgrammesRetried():
return retried(_that);case UniversityProgrammesRefreshed():
return refreshed(_that);case UniversityProgrammesLevelsLoaded():
return levelsLoaded(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UniversityProgrammesStarted value)?  started,TResult? Function( UniversityProgrammesLevelChanged value)?  levelChanged,TResult? Function( UniversityProgrammesNextPageRequested value)?  nextPageRequested,TResult? Function( UniversityProgrammesRetried value)?  retried,TResult? Function( UniversityProgrammesRefreshed value)?  refreshed,TResult? Function( UniversityProgrammesLevelsLoaded value)?  levelsLoaded,}){
final _that = this;
switch (_that) {
case UniversityProgrammesStarted() when started != null:
return started(_that);case UniversityProgrammesLevelChanged() when levelChanged != null:
return levelChanged(_that);case UniversityProgrammesNextPageRequested() when nextPageRequested != null:
return nextPageRequested(_that);case UniversityProgrammesRetried() when retried != null:
return retried(_that);case UniversityProgrammesRefreshed() when refreshed != null:
return refreshed(_that);case UniversityProgrammesLevelsLoaded() when levelsLoaded != null:
return levelsLoaded(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int? universityId,  int? levelId)?  started,TResult Function( int? levelId)?  levelChanged,TResult Function( bool retry)?  nextPageRequested,TResult Function()?  retried,TResult Function( Completer<void>? done)?  refreshed,TResult Function( List<Level> levels)?  levelsLoaded,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UniversityProgrammesStarted() when started != null:
return started(_that.universityId,_that.levelId);case UniversityProgrammesLevelChanged() when levelChanged != null:
return levelChanged(_that.levelId);case UniversityProgrammesNextPageRequested() when nextPageRequested != null:
return nextPageRequested(_that.retry);case UniversityProgrammesRetried() when retried != null:
return retried();case UniversityProgrammesRefreshed() when refreshed != null:
return refreshed(_that.done);case UniversityProgrammesLevelsLoaded() when levelsLoaded != null:
return levelsLoaded(_that.levels);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int? universityId,  int? levelId)  started,required TResult Function( int? levelId)  levelChanged,required TResult Function( bool retry)  nextPageRequested,required TResult Function()  retried,required TResult Function( Completer<void>? done)  refreshed,required TResult Function( List<Level> levels)  levelsLoaded,}) {final _that = this;
switch (_that) {
case UniversityProgrammesStarted():
return started(_that.universityId,_that.levelId);case UniversityProgrammesLevelChanged():
return levelChanged(_that.levelId);case UniversityProgrammesNextPageRequested():
return nextPageRequested(_that.retry);case UniversityProgrammesRetried():
return retried();case UniversityProgrammesRefreshed():
return refreshed(_that.done);case UniversityProgrammesLevelsLoaded():
return levelsLoaded(_that.levels);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int? universityId,  int? levelId)?  started,TResult? Function( int? levelId)?  levelChanged,TResult? Function( bool retry)?  nextPageRequested,TResult? Function()?  retried,TResult? Function( Completer<void>? done)?  refreshed,TResult? Function( List<Level> levels)?  levelsLoaded,}) {final _that = this;
switch (_that) {
case UniversityProgrammesStarted() when started != null:
return started(_that.universityId,_that.levelId);case UniversityProgrammesLevelChanged() when levelChanged != null:
return levelChanged(_that.levelId);case UniversityProgrammesNextPageRequested() when nextPageRequested != null:
return nextPageRequested(_that.retry);case UniversityProgrammesRetried() when retried != null:
return retried();case UniversityProgrammesRefreshed() when refreshed != null:
return refreshed(_that.done);case UniversityProgrammesLevelsLoaded() when levelsLoaded != null:
return levelsLoaded(_that.levels);case _:
  return null;

}
}

}

/// @nodoc


class UniversityProgrammesStarted implements UniversityProgrammesEvent {
  const UniversityProgrammesStarted({required this.universityId, this.levelId});
  

 final  int? universityId;
 final  int? levelId;

/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversityProgrammesStartedCopyWith<UniversityProgrammesStarted> get copyWith => _$UniversityProgrammesStartedCopyWithImpl<UniversityProgrammesStarted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityProgrammesStarted&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.levelId, levelId) || other.levelId == levelId));
}


@override
int get hashCode => Object.hash(runtimeType,universityId,levelId);

@override
String toString() {
  return 'UniversityProgrammesEvent.started(universityId: $universityId, levelId: $levelId)';
}


}

/// @nodoc
abstract mixin class $UniversityProgrammesStartedCopyWith<$Res> implements $UniversityProgrammesEventCopyWith<$Res> {
  factory $UniversityProgrammesStartedCopyWith(UniversityProgrammesStarted value, $Res Function(UniversityProgrammesStarted) _then) = _$UniversityProgrammesStartedCopyWithImpl;
@useResult
$Res call({
 int? universityId, int? levelId
});




}
/// @nodoc
class _$UniversityProgrammesStartedCopyWithImpl<$Res>
    implements $UniversityProgrammesStartedCopyWith<$Res> {
  _$UniversityProgrammesStartedCopyWithImpl(this._self, this._then);

  final UniversityProgrammesStarted _self;
  final $Res Function(UniversityProgrammesStarted) _then;

/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? universityId = freezed,Object? levelId = freezed,}) {
  return _then(UniversityProgrammesStarted(
universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as int?,levelId: freezed == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class UniversityProgrammesLevelChanged implements UniversityProgrammesEvent {
  const UniversityProgrammesLevelChanged(this.levelId);
  

 final  int? levelId;

/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversityProgrammesLevelChangedCopyWith<UniversityProgrammesLevelChanged> get copyWith => _$UniversityProgrammesLevelChangedCopyWithImpl<UniversityProgrammesLevelChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityProgrammesLevelChanged&&(identical(other.levelId, levelId) || other.levelId == levelId));
}


@override
int get hashCode => Object.hash(runtimeType,levelId);

@override
String toString() {
  return 'UniversityProgrammesEvent.levelChanged(levelId: $levelId)';
}


}

/// @nodoc
abstract mixin class $UniversityProgrammesLevelChangedCopyWith<$Res> implements $UniversityProgrammesEventCopyWith<$Res> {
  factory $UniversityProgrammesLevelChangedCopyWith(UniversityProgrammesLevelChanged value, $Res Function(UniversityProgrammesLevelChanged) _then) = _$UniversityProgrammesLevelChangedCopyWithImpl;
@useResult
$Res call({
 int? levelId
});




}
/// @nodoc
class _$UniversityProgrammesLevelChangedCopyWithImpl<$Res>
    implements $UniversityProgrammesLevelChangedCopyWith<$Res> {
  _$UniversityProgrammesLevelChangedCopyWithImpl(this._self, this._then);

  final UniversityProgrammesLevelChanged _self;
  final $Res Function(UniversityProgrammesLevelChanged) _then;

/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? levelId = freezed,}) {
  return _then(UniversityProgrammesLevelChanged(
freezed == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class UniversityProgrammesNextPageRequested implements UniversityProgrammesEvent {
  const UniversityProgrammesNextPageRequested({this.retry = false});
  

@JsonKey() final  bool retry;

/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversityProgrammesNextPageRequestedCopyWith<UniversityProgrammesNextPageRequested> get copyWith => _$UniversityProgrammesNextPageRequestedCopyWithImpl<UniversityProgrammesNextPageRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityProgrammesNextPageRequested&&(identical(other.retry, retry) || other.retry == retry));
}


@override
int get hashCode => Object.hash(runtimeType,retry);

@override
String toString() {
  return 'UniversityProgrammesEvent.nextPageRequested(retry: $retry)';
}


}

/// @nodoc
abstract mixin class $UniversityProgrammesNextPageRequestedCopyWith<$Res> implements $UniversityProgrammesEventCopyWith<$Res> {
  factory $UniversityProgrammesNextPageRequestedCopyWith(UniversityProgrammesNextPageRequested value, $Res Function(UniversityProgrammesNextPageRequested) _then) = _$UniversityProgrammesNextPageRequestedCopyWithImpl;
@useResult
$Res call({
 bool retry
});




}
/// @nodoc
class _$UniversityProgrammesNextPageRequestedCopyWithImpl<$Res>
    implements $UniversityProgrammesNextPageRequestedCopyWith<$Res> {
  _$UniversityProgrammesNextPageRequestedCopyWithImpl(this._self, this._then);

  final UniversityProgrammesNextPageRequested _self;
  final $Res Function(UniversityProgrammesNextPageRequested) _then;

/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? retry = null,}) {
  return _then(UniversityProgrammesNextPageRequested(
retry: null == retry ? _self.retry : retry // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class UniversityProgrammesRetried implements UniversityProgrammesEvent {
  const UniversityProgrammesRetried();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityProgrammesRetried);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UniversityProgrammesEvent.retried()';
}


}




/// @nodoc


class UniversityProgrammesRefreshed implements UniversityProgrammesEvent {
  const UniversityProgrammesRefreshed({this.done});
  

 final  Completer<void>? done;

/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversityProgrammesRefreshedCopyWith<UniversityProgrammesRefreshed> get copyWith => _$UniversityProgrammesRefreshedCopyWithImpl<UniversityProgrammesRefreshed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityProgrammesRefreshed&&(identical(other.done, done) || other.done == done));
}


@override
int get hashCode => Object.hash(runtimeType,done);

@override
String toString() {
  return 'UniversityProgrammesEvent.refreshed(done: $done)';
}


}

/// @nodoc
abstract mixin class $UniversityProgrammesRefreshedCopyWith<$Res> implements $UniversityProgrammesEventCopyWith<$Res> {
  factory $UniversityProgrammesRefreshedCopyWith(UniversityProgrammesRefreshed value, $Res Function(UniversityProgrammesRefreshed) _then) = _$UniversityProgrammesRefreshedCopyWithImpl;
@useResult
$Res call({
 Completer<void>? done
});




}
/// @nodoc
class _$UniversityProgrammesRefreshedCopyWithImpl<$Res>
    implements $UniversityProgrammesRefreshedCopyWith<$Res> {
  _$UniversityProgrammesRefreshedCopyWithImpl(this._self, this._then);

  final UniversityProgrammesRefreshed _self;
  final $Res Function(UniversityProgrammesRefreshed) _then;

/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? done = freezed,}) {
  return _then(UniversityProgrammesRefreshed(
done: freezed == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as Completer<void>?,
  ));
}


}

/// @nodoc


class UniversityProgrammesLevelsLoaded implements UniversityProgrammesEvent {
  const UniversityProgrammesLevelsLoaded(final  List<Level> levels): _levels = levels;
  

 final  List<Level> _levels;
 List<Level> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}


/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversityProgrammesLevelsLoadedCopyWith<UniversityProgrammesLevelsLoaded> get copyWith => _$UniversityProgrammesLevelsLoadedCopyWithImpl<UniversityProgrammesLevelsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityProgrammesLevelsLoaded&&const DeepCollectionEquality().equals(other._levels, _levels));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_levels));

@override
String toString() {
  return 'UniversityProgrammesEvent.levelsLoaded(levels: $levels)';
}


}

/// @nodoc
abstract mixin class $UniversityProgrammesLevelsLoadedCopyWith<$Res> implements $UniversityProgrammesEventCopyWith<$Res> {
  factory $UniversityProgrammesLevelsLoadedCopyWith(UniversityProgrammesLevelsLoaded value, $Res Function(UniversityProgrammesLevelsLoaded) _then) = _$UniversityProgrammesLevelsLoadedCopyWithImpl;
@useResult
$Res call({
 List<Level> levels
});




}
/// @nodoc
class _$UniversityProgrammesLevelsLoadedCopyWithImpl<$Res>
    implements $UniversityProgrammesLevelsLoadedCopyWith<$Res> {
  _$UniversityProgrammesLevelsLoadedCopyWithImpl(this._self, this._then);

  final UniversityProgrammesLevelsLoaded _self;
  final $Res Function(UniversityProgrammesLevelsLoaded) _then;

/// Create a copy of UniversityProgrammesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? levels = null,}) {
  return _then(UniversityProgrammesLevelsLoaded(
null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,
  ));
}


}

// dart format on
