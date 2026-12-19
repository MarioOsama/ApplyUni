// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'applications_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ApplicationsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApplicationsState()';
}


}

/// @nodoc
class $ApplicationsStateCopyWith<$Res>  {
$ApplicationsStateCopyWith(ApplicationsState _, $Res Function(ApplicationsState) __);
}


/// Adds pattern-matching-related methods to [ApplicationsState].
extension ApplicationsStatePatterns on ApplicationsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ApplicationsLoading value)?  loading,TResult Function( ApplicationsLoaded value)?  loaded,TResult Function( ApplicationsEmpty value)?  empty,TResult Function( ApplicationsFailure value)?  failure,TResult Function( ApplicationsOffline value)?  offline,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ApplicationsLoading() when loading != null:
return loading(_that);case ApplicationsLoaded() when loaded != null:
return loaded(_that);case ApplicationsEmpty() when empty != null:
return empty(_that);case ApplicationsFailure() when failure != null:
return failure(_that);case ApplicationsOffline() when offline != null:
return offline(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ApplicationsLoading value)  loading,required TResult Function( ApplicationsLoaded value)  loaded,required TResult Function( ApplicationsEmpty value)  empty,required TResult Function( ApplicationsFailure value)  failure,required TResult Function( ApplicationsOffline value)  offline,}){
final _that = this;
switch (_that) {
case ApplicationsLoading():
return loading(_that);case ApplicationsLoaded():
return loaded(_that);case ApplicationsEmpty():
return empty(_that);case ApplicationsFailure():
return failure(_that);case ApplicationsOffline():
return offline(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ApplicationsLoading value)?  loading,TResult? Function( ApplicationsLoaded value)?  loaded,TResult? Function( ApplicationsEmpty value)?  empty,TResult? Function( ApplicationsFailure value)?  failure,TResult? Function( ApplicationsOffline value)?  offline,}){
final _that = this;
switch (_that) {
case ApplicationsLoading() when loading != null:
return loading(_that);case ApplicationsLoaded() when loaded != null:
return loaded(_that);case ApplicationsEmpty() when empty != null:
return empty(_that);case ApplicationsFailure() when failure != null:
return failure(_that);case ApplicationsOffline() when offline != null:
return offline(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<ApplicationSummary> items,  Map<int, ApplicationLabels> labels,  bool refreshing,  ApplicationsEffect? effect)?  loaded,TResult Function()?  empty,TResult Function( Failure failure)?  failure,TResult Function()?  offline,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ApplicationsLoading() when loading != null:
return loading();case ApplicationsLoaded() when loaded != null:
return loaded(_that.items,_that.labels,_that.refreshing,_that.effect);case ApplicationsEmpty() when empty != null:
return empty();case ApplicationsFailure() when failure != null:
return failure(_that.failure);case ApplicationsOffline() when offline != null:
return offline();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<ApplicationSummary> items,  Map<int, ApplicationLabels> labels,  bool refreshing,  ApplicationsEffect? effect)  loaded,required TResult Function()  empty,required TResult Function( Failure failure)  failure,required TResult Function()  offline,}) {final _that = this;
switch (_that) {
case ApplicationsLoading():
return loading();case ApplicationsLoaded():
return loaded(_that.items,_that.labels,_that.refreshing,_that.effect);case ApplicationsEmpty():
return empty();case ApplicationsFailure():
return failure(_that.failure);case ApplicationsOffline():
return offline();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<ApplicationSummary> items,  Map<int, ApplicationLabels> labels,  bool refreshing,  ApplicationsEffect? effect)?  loaded,TResult? Function()?  empty,TResult? Function( Failure failure)?  failure,TResult? Function()?  offline,}) {final _that = this;
switch (_that) {
case ApplicationsLoading() when loading != null:
return loading();case ApplicationsLoaded() when loaded != null:
return loaded(_that.items,_that.labels,_that.refreshing,_that.effect);case ApplicationsEmpty() when empty != null:
return empty();case ApplicationsFailure() when failure != null:
return failure(_that.failure);case ApplicationsOffline() when offline != null:
return offline();case _:
  return null;

}
}

}

/// @nodoc


class ApplicationsLoading implements ApplicationsState {
  const ApplicationsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApplicationsState.loading()';
}


}




/// @nodoc


class ApplicationsLoaded implements ApplicationsState {
  const ApplicationsLoaded({required final  List<ApplicationSummary> items, final  Map<int, ApplicationLabels> labels = const <int, ApplicationLabels>{}, this.refreshing = false, this.effect}): _items = items,_labels = labels;
  

 final  List<ApplicationSummary> _items;
 List<ApplicationSummary> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  Map<int, ApplicationLabels> _labels;
@JsonKey() Map<int, ApplicationLabels> get labels {
  if (_labels is EqualUnmodifiableMapView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_labels);
}

@JsonKey() final  bool refreshing;
 final  ApplicationsEffect? effect;

/// Create a copy of ApplicationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplicationsLoadedCopyWith<ApplicationsLoaded> get copyWith => _$ApplicationsLoadedCopyWithImpl<ApplicationsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationsLoaded&&const DeepCollectionEquality().equals(other._items, _items)&&const DeepCollectionEquality().equals(other._labels, _labels)&&(identical(other.refreshing, refreshing) || other.refreshing == refreshing)&&(identical(other.effect, effect) || other.effect == effect));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_labels),refreshing,effect);

@override
String toString() {
  return 'ApplicationsState.loaded(items: $items, labels: $labels, refreshing: $refreshing, effect: $effect)';
}


}

/// @nodoc
abstract mixin class $ApplicationsLoadedCopyWith<$Res> implements $ApplicationsStateCopyWith<$Res> {
  factory $ApplicationsLoadedCopyWith(ApplicationsLoaded value, $Res Function(ApplicationsLoaded) _then) = _$ApplicationsLoadedCopyWithImpl;
@useResult
$Res call({
 List<ApplicationSummary> items, Map<int, ApplicationLabels> labels, bool refreshing, ApplicationsEffect? effect
});




}
/// @nodoc
class _$ApplicationsLoadedCopyWithImpl<$Res>
    implements $ApplicationsLoadedCopyWith<$Res> {
  _$ApplicationsLoadedCopyWithImpl(this._self, this._then);

  final ApplicationsLoaded _self;
  final $Res Function(ApplicationsLoaded) _then;

/// Create a copy of ApplicationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? labels = null,Object? refreshing = null,Object? effect = freezed,}) {
  return _then(ApplicationsLoaded(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ApplicationSummary>,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as Map<int, ApplicationLabels>,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,effect: freezed == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as ApplicationsEffect?,
  ));
}


}

/// @nodoc


class ApplicationsEmpty implements ApplicationsState {
  const ApplicationsEmpty();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationsEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApplicationsState.empty()';
}


}




/// @nodoc


class ApplicationsFailure implements ApplicationsState {
  const ApplicationsFailure(this.failure);
  

 final  Failure failure;

/// Create a copy of ApplicationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplicationsFailureCopyWith<ApplicationsFailure> get copyWith => _$ApplicationsFailureCopyWithImpl<ApplicationsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationsFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'ApplicationsState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ApplicationsFailureCopyWith<$Res> implements $ApplicationsStateCopyWith<$Res> {
  factory $ApplicationsFailureCopyWith(ApplicationsFailure value, $Res Function(ApplicationsFailure) _then) = _$ApplicationsFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$ApplicationsFailureCopyWithImpl<$Res>
    implements $ApplicationsFailureCopyWith<$Res> {
  _$ApplicationsFailureCopyWithImpl(this._self, this._then);

  final ApplicationsFailure _self;
  final $Res Function(ApplicationsFailure) _then;

/// Create a copy of ApplicationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ApplicationsFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of ApplicationsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc


class ApplicationsOffline implements ApplicationsState {
  const ApplicationsOffline();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationsOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApplicationsState.offline()';
}


}




// dart format on
