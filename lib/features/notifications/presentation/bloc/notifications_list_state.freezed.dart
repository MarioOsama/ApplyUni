// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notifications_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationsListState {

 NotificationsListView get view; List<AppNotification> get newItems; List<AppNotification> get earlierItems; bool get refreshing; Failure? get failure;
/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsListStateCopyWith<NotificationsListState> get copyWith => _$NotificationsListStateCopyWithImpl<NotificationsListState>(this as NotificationsListState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsListState&&(identical(other.view, view) || other.view == view)&&const DeepCollectionEquality().equals(other.newItems, newItems)&&const DeepCollectionEquality().equals(other.earlierItems, earlierItems)&&(identical(other.refreshing, refreshing) || other.refreshing == refreshing)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,view,const DeepCollectionEquality().hash(newItems),const DeepCollectionEquality().hash(earlierItems),refreshing,failure);



}

/// @nodoc
abstract mixin class $NotificationsListStateCopyWith<$Res>  {
  factory $NotificationsListStateCopyWith(NotificationsListState value, $Res Function(NotificationsListState) _then) = _$NotificationsListStateCopyWithImpl;
@useResult
$Res call({
 NotificationsListView view, List<AppNotification> newItems, List<AppNotification> earlierItems, bool refreshing, Failure? failure
});


$FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$NotificationsListStateCopyWithImpl<$Res>
    implements $NotificationsListStateCopyWith<$Res> {
  _$NotificationsListStateCopyWithImpl(this._self, this._then);

  final NotificationsListState _self;
  final $Res Function(NotificationsListState) _then;

/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? view = null,Object? newItems = null,Object? earlierItems = null,Object? refreshing = null,Object? failure = freezed,}) {
  return _then(_self.copyWith(
view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as NotificationsListView,newItems: null == newItems ? _self.newItems : newItems // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,earlierItems: null == earlierItems ? _self.earlierItems : earlierItems // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of NotificationsListState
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


/// Adds pattern-matching-related methods to [NotificationsListState].
extension NotificationsListStatePatterns on NotificationsListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationsListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationsListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationsListState value)  $default,){
final _that = this;
switch (_that) {
case _NotificationsListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationsListState value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationsListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NotificationsListView view,  List<AppNotification> newItems,  List<AppNotification> earlierItems,  bool refreshing,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationsListState() when $default != null:
return $default(_that.view,_that.newItems,_that.earlierItems,_that.refreshing,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NotificationsListView view,  List<AppNotification> newItems,  List<AppNotification> earlierItems,  bool refreshing,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _NotificationsListState():
return $default(_that.view,_that.newItems,_that.earlierItems,_that.refreshing,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NotificationsListView view,  List<AppNotification> newItems,  List<AppNotification> earlierItems,  bool refreshing,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _NotificationsListState() when $default != null:
return $default(_that.view,_that.newItems,_that.earlierItems,_that.refreshing,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationsListState extends NotificationsListState {
  const _NotificationsListState({this.view = NotificationsListView.loading, final  List<AppNotification> newItems = const <AppNotification>[], final  List<AppNotification> earlierItems = const <AppNotification>[], this.refreshing = false, this.failure}): _newItems = newItems,_earlierItems = earlierItems,super._();
  

@override@JsonKey() final  NotificationsListView view;
 final  List<AppNotification> _newItems;
@override@JsonKey() List<AppNotification> get newItems {
  if (_newItems is EqualUnmodifiableListView) return _newItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_newItems);
}

 final  List<AppNotification> _earlierItems;
@override@JsonKey() List<AppNotification> get earlierItems {
  if (_earlierItems is EqualUnmodifiableListView) return _earlierItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_earlierItems);
}

@override@JsonKey() final  bool refreshing;
@override final  Failure? failure;

/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationsListStateCopyWith<_NotificationsListState> get copyWith => __$NotificationsListStateCopyWithImpl<_NotificationsListState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationsListState&&(identical(other.view, view) || other.view == view)&&const DeepCollectionEquality().equals(other._newItems, _newItems)&&const DeepCollectionEquality().equals(other._earlierItems, _earlierItems)&&(identical(other.refreshing, refreshing) || other.refreshing == refreshing)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,view,const DeepCollectionEquality().hash(_newItems),const DeepCollectionEquality().hash(_earlierItems),refreshing,failure);



}

/// @nodoc
abstract mixin class _$NotificationsListStateCopyWith<$Res> implements $NotificationsListStateCopyWith<$Res> {
  factory _$NotificationsListStateCopyWith(_NotificationsListState value, $Res Function(_NotificationsListState) _then) = __$NotificationsListStateCopyWithImpl;
@override @useResult
$Res call({
 NotificationsListView view, List<AppNotification> newItems, List<AppNotification> earlierItems, bool refreshing, Failure? failure
});


@override $FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$NotificationsListStateCopyWithImpl<$Res>
    implements _$NotificationsListStateCopyWith<$Res> {
  __$NotificationsListStateCopyWithImpl(this._self, this._then);

  final _NotificationsListState _self;
  final $Res Function(_NotificationsListState) _then;

/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? view = null,Object? newItems = null,Object? earlierItems = null,Object? refreshing = null,Object? failure = freezed,}) {
  return _then(_NotificationsListState(
view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as NotificationsListView,newItems: null == newItems ? _self._newItems : newItems // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,earlierItems: null == earlierItems ? _self._earlierItems : earlierItems // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of NotificationsListState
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
