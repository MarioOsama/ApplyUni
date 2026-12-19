// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'documents_summary_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentsSummaryState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsSummaryState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DocumentsSummaryState()';
}


}

/// @nodoc
class $DocumentsSummaryStateCopyWith<$Res>  {
$DocumentsSummaryStateCopyWith(DocumentsSummaryState _, $Res Function(DocumentsSummaryState) __);
}


/// Adds pattern-matching-related methods to [DocumentsSummaryState].
extension DocumentsSummaryStatePatterns on DocumentsSummaryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DocumentsSummaryUnknown value)?  unknown,TResult Function( DocumentsSummaryKnown value)?  known,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DocumentsSummaryUnknown() when unknown != null:
return unknown(_that);case DocumentsSummaryKnown() when known != null:
return known(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DocumentsSummaryUnknown value)  unknown,required TResult Function( DocumentsSummaryKnown value)  known,}){
final _that = this;
switch (_that) {
case DocumentsSummaryUnknown():
return unknown(_that);case DocumentsSummaryKnown():
return known(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DocumentsSummaryUnknown value)?  unknown,TResult? Function( DocumentsSummaryKnown value)?  known,}){
final _that = this;
switch (_that) {
case DocumentsSummaryUnknown() when unknown != null:
return unknown(_that);case DocumentsSummaryKnown() when known != null:
return known(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  unknown,TResult Function( DocumentsStatus status)?  known,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DocumentsSummaryUnknown() when unknown != null:
return unknown();case DocumentsSummaryKnown() when known != null:
return known(_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  unknown,required TResult Function( DocumentsStatus status)  known,}) {final _that = this;
switch (_that) {
case DocumentsSummaryUnknown():
return unknown();case DocumentsSummaryKnown():
return known(_that.status);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  unknown,TResult? Function( DocumentsStatus status)?  known,}) {final _that = this;
switch (_that) {
case DocumentsSummaryUnknown() when unknown != null:
return unknown();case DocumentsSummaryKnown() when known != null:
return known(_that.status);case _:
  return null;

}
}

}

/// @nodoc


class DocumentsSummaryUnknown implements DocumentsSummaryState {
  const DocumentsSummaryUnknown();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsSummaryUnknown);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DocumentsSummaryState.unknown()';
}


}




/// @nodoc


class DocumentsSummaryKnown implements DocumentsSummaryState {
  const DocumentsSummaryKnown(this.status);
  

 final  DocumentsStatus status;

/// Create a copy of DocumentsSummaryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentsSummaryKnownCopyWith<DocumentsSummaryKnown> get copyWith => _$DocumentsSummaryKnownCopyWithImpl<DocumentsSummaryKnown>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsSummaryKnown&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,status);

@override
String toString() {
  return 'DocumentsSummaryState.known(status: $status)';
}


}

/// @nodoc
abstract mixin class $DocumentsSummaryKnownCopyWith<$Res> implements $DocumentsSummaryStateCopyWith<$Res> {
  factory $DocumentsSummaryKnownCopyWith(DocumentsSummaryKnown value, $Res Function(DocumentsSummaryKnown) _then) = _$DocumentsSummaryKnownCopyWithImpl;
@useResult
$Res call({
 DocumentsStatus status
});




}
/// @nodoc
class _$DocumentsSummaryKnownCopyWithImpl<$Res>
    implements $DocumentsSummaryKnownCopyWith<$Res> {
  _$DocumentsSummaryKnownCopyWithImpl(this._self, this._then);

  final DocumentsSummaryKnown _self;
  final $Res Function(DocumentsSummaryKnown) _then;

/// Create a copy of DocumentsSummaryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? status = null,}) {
  return _then(DocumentsSummaryKnown(
null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DocumentsStatus,
  ));
}


}

// dart format on
