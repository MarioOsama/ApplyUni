// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'documents_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DocumentsState()';
}


}

/// @nodoc
class $DocumentsStateCopyWith<$Res>  {
$DocumentsStateCopyWith(DocumentsState _, $Res Function(DocumentsState) __);
}


/// Adds pattern-matching-related methods to [DocumentsState].
extension DocumentsStatePatterns on DocumentsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DocumentsLoading value)?  loading,TResult Function( DocumentsLoaded value)?  loaded,TResult Function( DocumentsFailure value)?  failure,TResult Function( DocumentsOffline value)?  offline,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DocumentsLoading() when loading != null:
return loading(_that);case DocumentsLoaded() when loaded != null:
return loaded(_that);case DocumentsFailure() when failure != null:
return failure(_that);case DocumentsOffline() when offline != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DocumentsLoading value)  loading,required TResult Function( DocumentsLoaded value)  loaded,required TResult Function( DocumentsFailure value)  failure,required TResult Function( DocumentsOffline value)  offline,}){
final _that = this;
switch (_that) {
case DocumentsLoading():
return loading(_that);case DocumentsLoaded():
return loaded(_that);case DocumentsFailure():
return failure(_that);case DocumentsOffline():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DocumentsLoading value)?  loading,TResult? Function( DocumentsLoaded value)?  loaded,TResult? Function( DocumentsFailure value)?  failure,TResult? Function( DocumentsOffline value)?  offline,}){
final _that = this;
switch (_that) {
case DocumentsLoading() when loading != null:
return loading(_that);case DocumentsLoaded() when loaded != null:
return loaded(_that);case DocumentsFailure() when failure != null:
return failure(_that);case DocumentsOffline() when offline != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( DocumentsStatus status,  Map<DocumentType, UploadJob> uploads,  bool offline,  Set<DocumentType> deleting)?  loaded,TResult Function( Failure failure)?  failure,TResult Function()?  offline,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DocumentsLoading() when loading != null:
return loading();case DocumentsLoaded() when loaded != null:
return loaded(_that.status,_that.uploads,_that.offline,_that.deleting);case DocumentsFailure() when failure != null:
return failure(_that.failure);case DocumentsOffline() when offline != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( DocumentsStatus status,  Map<DocumentType, UploadJob> uploads,  bool offline,  Set<DocumentType> deleting)  loaded,required TResult Function( Failure failure)  failure,required TResult Function()  offline,}) {final _that = this;
switch (_that) {
case DocumentsLoading():
return loading();case DocumentsLoaded():
return loaded(_that.status,_that.uploads,_that.offline,_that.deleting);case DocumentsFailure():
return failure(_that.failure);case DocumentsOffline():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( DocumentsStatus status,  Map<DocumentType, UploadJob> uploads,  bool offline,  Set<DocumentType> deleting)?  loaded,TResult? Function( Failure failure)?  failure,TResult? Function()?  offline,}) {final _that = this;
switch (_that) {
case DocumentsLoading() when loading != null:
return loading();case DocumentsLoaded() when loaded != null:
return loaded(_that.status,_that.uploads,_that.offline,_that.deleting);case DocumentsFailure() when failure != null:
return failure(_that.failure);case DocumentsOffline() when offline != null:
return offline();case _:
  return null;

}
}

}

/// @nodoc


class DocumentsLoading implements DocumentsState {
  const DocumentsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DocumentsState.loading()';
}


}




/// @nodoc


class DocumentsLoaded implements DocumentsState {
  const DocumentsLoaded({required this.status, final  Map<DocumentType, UploadJob> uploads = const <DocumentType, UploadJob>{}, this.offline = false, final  Set<DocumentType> deleting = const <DocumentType>{}}): _uploads = uploads,_deleting = deleting;
  

 final  DocumentsStatus status;
 final  Map<DocumentType, UploadJob> _uploads;
@JsonKey() Map<DocumentType, UploadJob> get uploads {
  if (_uploads is EqualUnmodifiableMapView) return _uploads;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_uploads);
}

@JsonKey() final  bool offline;
 final  Set<DocumentType> _deleting;
@JsonKey() Set<DocumentType> get deleting {
  if (_deleting is EqualUnmodifiableSetView) return _deleting;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_deleting);
}


/// Create a copy of DocumentsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentsLoadedCopyWith<DocumentsLoaded> get copyWith => _$DocumentsLoadedCopyWithImpl<DocumentsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsLoaded&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._uploads, _uploads)&&(identical(other.offline, offline) || other.offline == offline)&&const DeepCollectionEquality().equals(other._deleting, _deleting));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_uploads),offline,const DeepCollectionEquality().hash(_deleting));

@override
String toString() {
  return 'DocumentsState.loaded(status: $status, uploads: $uploads, offline: $offline, deleting: $deleting)';
}


}

/// @nodoc
abstract mixin class $DocumentsLoadedCopyWith<$Res> implements $DocumentsStateCopyWith<$Res> {
  factory $DocumentsLoadedCopyWith(DocumentsLoaded value, $Res Function(DocumentsLoaded) _then) = _$DocumentsLoadedCopyWithImpl;
@useResult
$Res call({
 DocumentsStatus status, Map<DocumentType, UploadJob> uploads, bool offline, Set<DocumentType> deleting
});




}
/// @nodoc
class _$DocumentsLoadedCopyWithImpl<$Res>
    implements $DocumentsLoadedCopyWith<$Res> {
  _$DocumentsLoadedCopyWithImpl(this._self, this._then);

  final DocumentsLoaded _self;
  final $Res Function(DocumentsLoaded) _then;

/// Create a copy of DocumentsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? status = null,Object? uploads = null,Object? offline = null,Object? deleting = null,}) {
  return _then(DocumentsLoaded(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DocumentsStatus,uploads: null == uploads ? _self._uploads : uploads // ignore: cast_nullable_to_non_nullable
as Map<DocumentType, UploadJob>,offline: null == offline ? _self.offline : offline // ignore: cast_nullable_to_non_nullable
as bool,deleting: null == deleting ? _self._deleting : deleting // ignore: cast_nullable_to_non_nullable
as Set<DocumentType>,
  ));
}


}

/// @nodoc


class DocumentsFailure implements DocumentsState {
  const DocumentsFailure(this.failure);
  

 final  Failure failure;

/// Create a copy of DocumentsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentsFailureCopyWith<DocumentsFailure> get copyWith => _$DocumentsFailureCopyWithImpl<DocumentsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'DocumentsState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $DocumentsFailureCopyWith<$Res> implements $DocumentsStateCopyWith<$Res> {
  factory $DocumentsFailureCopyWith(DocumentsFailure value, $Res Function(DocumentsFailure) _then) = _$DocumentsFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$DocumentsFailureCopyWithImpl<$Res>
    implements $DocumentsFailureCopyWith<$Res> {
  _$DocumentsFailureCopyWithImpl(this._self, this._then);

  final DocumentsFailure _self;
  final $Res Function(DocumentsFailure) _then;

/// Create a copy of DocumentsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(DocumentsFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of DocumentsState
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


class DocumentsOffline implements DocumentsState {
  const DocumentsOffline();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DocumentsState.offline()';
}


}




// dart format on
