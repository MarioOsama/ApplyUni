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
mixin _$NotificationsMessage {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotificationsMessage()';
}


}

/// @nodoc
class $NotificationsMessageCopyWith<$Res>  {
$NotificationsMessageCopyWith(NotificationsMessage _, $Res Function(NotificationsMessage) __);
}


/// Adds pattern-matching-related methods to [NotificationsMessage].
extension NotificationsMessagePatterns on NotificationsMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NotificationsMessageNone value)?  none,TResult Function( NotificationsMarkReadFailed value)?  markReadFailed,TResult Function( NotificationsMarkReadOffline value)?  markReadOffline,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NotificationsMessageNone() when none != null:
return none(_that);case NotificationsMarkReadFailed() when markReadFailed != null:
return markReadFailed(_that);case NotificationsMarkReadOffline() when markReadOffline != null:
return markReadOffline(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NotificationsMessageNone value)  none,required TResult Function( NotificationsMarkReadFailed value)  markReadFailed,required TResult Function( NotificationsMarkReadOffline value)  markReadOffline,}){
final _that = this;
switch (_that) {
case NotificationsMessageNone():
return none(_that);case NotificationsMarkReadFailed():
return markReadFailed(_that);case NotificationsMarkReadOffline():
return markReadOffline(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NotificationsMessageNone value)?  none,TResult? Function( NotificationsMarkReadFailed value)?  markReadFailed,TResult? Function( NotificationsMarkReadOffline value)?  markReadOffline,}){
final _that = this;
switch (_that) {
case NotificationsMessageNone() when none != null:
return none(_that);case NotificationsMarkReadFailed() when markReadFailed != null:
return markReadFailed(_that);case NotificationsMarkReadOffline() when markReadOffline != null:
return markReadOffline(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  none,TResult Function( int id)?  markReadFailed,TResult Function( int id)?  markReadOffline,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NotificationsMessageNone() when none != null:
return none();case NotificationsMarkReadFailed() when markReadFailed != null:
return markReadFailed(_that.id);case NotificationsMarkReadOffline() when markReadOffline != null:
return markReadOffline(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  none,required TResult Function( int id)  markReadFailed,required TResult Function( int id)  markReadOffline,}) {final _that = this;
switch (_that) {
case NotificationsMessageNone():
return none();case NotificationsMarkReadFailed():
return markReadFailed(_that.id);case NotificationsMarkReadOffline():
return markReadOffline(_that.id);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  none,TResult? Function( int id)?  markReadFailed,TResult? Function( int id)?  markReadOffline,}) {final _that = this;
switch (_that) {
case NotificationsMessageNone() when none != null:
return none();case NotificationsMarkReadFailed() when markReadFailed != null:
return markReadFailed(_that.id);case NotificationsMarkReadOffline() when markReadOffline != null:
return markReadOffline(_that.id);case _:
  return null;

}
}

}

/// @nodoc


class NotificationsMessageNone implements NotificationsMessage {
  const NotificationsMessageNone();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsMessageNone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotificationsMessage.none()';
}


}




/// @nodoc


class NotificationsMarkReadFailed implements NotificationsMessage {
  const NotificationsMarkReadFailed(this.id);
  

 final  int id;

/// Create a copy of NotificationsMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsMarkReadFailedCopyWith<NotificationsMarkReadFailed> get copyWith => _$NotificationsMarkReadFailedCopyWithImpl<NotificationsMarkReadFailed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsMarkReadFailed&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'NotificationsMessage.markReadFailed(id: $id)';
}


}

/// @nodoc
abstract mixin class $NotificationsMarkReadFailedCopyWith<$Res> implements $NotificationsMessageCopyWith<$Res> {
  factory $NotificationsMarkReadFailedCopyWith(NotificationsMarkReadFailed value, $Res Function(NotificationsMarkReadFailed) _then) = _$NotificationsMarkReadFailedCopyWithImpl;
@useResult
$Res call({
 int id
});




}
/// @nodoc
class _$NotificationsMarkReadFailedCopyWithImpl<$Res>
    implements $NotificationsMarkReadFailedCopyWith<$Res> {
  _$NotificationsMarkReadFailedCopyWithImpl(this._self, this._then);

  final NotificationsMarkReadFailed _self;
  final $Res Function(NotificationsMarkReadFailed) _then;

/// Create a copy of NotificationsMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(NotificationsMarkReadFailed(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class NotificationsMarkReadOffline implements NotificationsMessage {
  const NotificationsMarkReadOffline(this.id);
  

 final  int id;

/// Create a copy of NotificationsMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsMarkReadOfflineCopyWith<NotificationsMarkReadOffline> get copyWith => _$NotificationsMarkReadOfflineCopyWithImpl<NotificationsMarkReadOffline>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsMarkReadOffline&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'NotificationsMessage.markReadOffline(id: $id)';
}


}

/// @nodoc
abstract mixin class $NotificationsMarkReadOfflineCopyWith<$Res> implements $NotificationsMessageCopyWith<$Res> {
  factory $NotificationsMarkReadOfflineCopyWith(NotificationsMarkReadOffline value, $Res Function(NotificationsMarkReadOffline) _then) = _$NotificationsMarkReadOfflineCopyWithImpl;
@useResult
$Res call({
 int id
});




}
/// @nodoc
class _$NotificationsMarkReadOfflineCopyWithImpl<$Res>
    implements $NotificationsMarkReadOfflineCopyWith<$Res> {
  _$NotificationsMarkReadOfflineCopyWithImpl(this._self, this._then);

  final NotificationsMarkReadOffline _self;
  final $Res Function(NotificationsMarkReadOffline) _then;

/// Create a copy of NotificationsMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(NotificationsMarkReadOffline(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$NotificationsListState {

 NotificationsListView get view; List<AppNotification> get newItems; List<AppNotification> get earlierItems; Set<int> get readDuringVisit; NotificationsMessage get message; bool get refreshing; bool get notificationsOff; Failure? get failure; int? get highlightId;
/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsListStateCopyWith<NotificationsListState> get copyWith => _$NotificationsListStateCopyWithImpl<NotificationsListState>(this as NotificationsListState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsListState&&(identical(other.view, view) || other.view == view)&&const DeepCollectionEquality().equals(other.newItems, newItems)&&const DeepCollectionEquality().equals(other.earlierItems, earlierItems)&&const DeepCollectionEquality().equals(other.readDuringVisit, readDuringVisit)&&(identical(other.message, message) || other.message == message)&&(identical(other.refreshing, refreshing) || other.refreshing == refreshing)&&(identical(other.notificationsOff, notificationsOff) || other.notificationsOff == notificationsOff)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.highlightId, highlightId) || other.highlightId == highlightId));
}


@override
int get hashCode => Object.hash(runtimeType,view,const DeepCollectionEquality().hash(newItems),const DeepCollectionEquality().hash(earlierItems),const DeepCollectionEquality().hash(readDuringVisit),message,refreshing,notificationsOff,failure,highlightId);



}

/// @nodoc
abstract mixin class $NotificationsListStateCopyWith<$Res>  {
  factory $NotificationsListStateCopyWith(NotificationsListState value, $Res Function(NotificationsListState) _then) = _$NotificationsListStateCopyWithImpl;
@useResult
$Res call({
 NotificationsListView view, List<AppNotification> newItems, List<AppNotification> earlierItems, Set<int> readDuringVisit, NotificationsMessage message, bool refreshing, bool notificationsOff, Failure? failure, int? highlightId
});


$NotificationsMessageCopyWith<$Res> get message;$FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$NotificationsListStateCopyWithImpl<$Res>
    implements $NotificationsListStateCopyWith<$Res> {
  _$NotificationsListStateCopyWithImpl(this._self, this._then);

  final NotificationsListState _self;
  final $Res Function(NotificationsListState) _then;

/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? view = null,Object? newItems = null,Object? earlierItems = null,Object? readDuringVisit = null,Object? message = null,Object? refreshing = null,Object? notificationsOff = null,Object? failure = freezed,Object? highlightId = freezed,}) {
  return _then(_self.copyWith(
view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as NotificationsListView,newItems: null == newItems ? _self.newItems : newItems // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,earlierItems: null == earlierItems ? _self.earlierItems : earlierItems // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,readDuringVisit: null == readDuringVisit ? _self.readDuringVisit : readDuringVisit // ignore: cast_nullable_to_non_nullable
as Set<int>,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as NotificationsMessage,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,notificationsOff: null == notificationsOff ? _self.notificationsOff : notificationsOff // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,highlightId: freezed == highlightId ? _self.highlightId : highlightId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationsMessageCopyWith<$Res> get message {
  
  return $NotificationsMessageCopyWith<$Res>(_self.message, (value) {
    return _then(_self.copyWith(message: value));
  });
}/// Create a copy of NotificationsListState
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NotificationsListView view,  List<AppNotification> newItems,  List<AppNotification> earlierItems,  Set<int> readDuringVisit,  NotificationsMessage message,  bool refreshing,  bool notificationsOff,  Failure? failure,  int? highlightId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationsListState() when $default != null:
return $default(_that.view,_that.newItems,_that.earlierItems,_that.readDuringVisit,_that.message,_that.refreshing,_that.notificationsOff,_that.failure,_that.highlightId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NotificationsListView view,  List<AppNotification> newItems,  List<AppNotification> earlierItems,  Set<int> readDuringVisit,  NotificationsMessage message,  bool refreshing,  bool notificationsOff,  Failure? failure,  int? highlightId)  $default,) {final _that = this;
switch (_that) {
case _NotificationsListState():
return $default(_that.view,_that.newItems,_that.earlierItems,_that.readDuringVisit,_that.message,_that.refreshing,_that.notificationsOff,_that.failure,_that.highlightId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NotificationsListView view,  List<AppNotification> newItems,  List<AppNotification> earlierItems,  Set<int> readDuringVisit,  NotificationsMessage message,  bool refreshing,  bool notificationsOff,  Failure? failure,  int? highlightId)?  $default,) {final _that = this;
switch (_that) {
case _NotificationsListState() when $default != null:
return $default(_that.view,_that.newItems,_that.earlierItems,_that.readDuringVisit,_that.message,_that.refreshing,_that.notificationsOff,_that.failure,_that.highlightId);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationsListState extends NotificationsListState {
  const _NotificationsListState({this.view = NotificationsListView.loading, final  List<AppNotification> newItems = const <AppNotification>[], final  List<AppNotification> earlierItems = const <AppNotification>[], final  Set<int> readDuringVisit = const <int>{}, this.message = const NotificationsMessage.none(), this.refreshing = false, this.notificationsOff = false, this.failure, this.highlightId}): _newItems = newItems,_earlierItems = earlierItems,_readDuringVisit = readDuringVisit,super._();
  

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

 final  Set<int> _readDuringVisit;
@override@JsonKey() Set<int> get readDuringVisit {
  if (_readDuringVisit is EqualUnmodifiableSetView) return _readDuringVisit;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_readDuringVisit);
}

@override@JsonKey() final  NotificationsMessage message;
@override@JsonKey() final  bool refreshing;
@override@JsonKey() final  bool notificationsOff;
@override final  Failure? failure;
@override final  int? highlightId;

/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationsListStateCopyWith<_NotificationsListState> get copyWith => __$NotificationsListStateCopyWithImpl<_NotificationsListState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationsListState&&(identical(other.view, view) || other.view == view)&&const DeepCollectionEquality().equals(other._newItems, _newItems)&&const DeepCollectionEquality().equals(other._earlierItems, _earlierItems)&&const DeepCollectionEquality().equals(other._readDuringVisit, _readDuringVisit)&&(identical(other.message, message) || other.message == message)&&(identical(other.refreshing, refreshing) || other.refreshing == refreshing)&&(identical(other.notificationsOff, notificationsOff) || other.notificationsOff == notificationsOff)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.highlightId, highlightId) || other.highlightId == highlightId));
}


@override
int get hashCode => Object.hash(runtimeType,view,const DeepCollectionEquality().hash(_newItems),const DeepCollectionEquality().hash(_earlierItems),const DeepCollectionEquality().hash(_readDuringVisit),message,refreshing,notificationsOff,failure,highlightId);



}

/// @nodoc
abstract mixin class _$NotificationsListStateCopyWith<$Res> implements $NotificationsListStateCopyWith<$Res> {
  factory _$NotificationsListStateCopyWith(_NotificationsListState value, $Res Function(_NotificationsListState) _then) = __$NotificationsListStateCopyWithImpl;
@override @useResult
$Res call({
 NotificationsListView view, List<AppNotification> newItems, List<AppNotification> earlierItems, Set<int> readDuringVisit, NotificationsMessage message, bool refreshing, bool notificationsOff, Failure? failure, int? highlightId
});


@override $NotificationsMessageCopyWith<$Res> get message;@override $FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$NotificationsListStateCopyWithImpl<$Res>
    implements _$NotificationsListStateCopyWith<$Res> {
  __$NotificationsListStateCopyWithImpl(this._self, this._then);

  final _NotificationsListState _self;
  final $Res Function(_NotificationsListState) _then;

/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? view = null,Object? newItems = null,Object? earlierItems = null,Object? readDuringVisit = null,Object? message = null,Object? refreshing = null,Object? notificationsOff = null,Object? failure = freezed,Object? highlightId = freezed,}) {
  return _then(_NotificationsListState(
view: null == view ? _self.view : view // ignore: cast_nullable_to_non_nullable
as NotificationsListView,newItems: null == newItems ? _self._newItems : newItems // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,earlierItems: null == earlierItems ? _self._earlierItems : earlierItems // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,readDuringVisit: null == readDuringVisit ? _self._readDuringVisit : readDuringVisit // ignore: cast_nullable_to_non_nullable
as Set<int>,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as NotificationsMessage,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,notificationsOff: null == notificationsOff ? _self.notificationsOff : notificationsOff // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,highlightId: freezed == highlightId ? _self.highlightId : highlightId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of NotificationsListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationsMessageCopyWith<$Res> get message {
  
  return $NotificationsMessageCopyWith<$Res>(_self.message, (value) {
    return _then(_self.copyWith(message: value));
  });
}/// Create a copy of NotificationsListState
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
