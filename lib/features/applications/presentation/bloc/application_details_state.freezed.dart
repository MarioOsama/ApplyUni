// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'application_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ApplicationDetailsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationDetailsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApplicationDetailsState()';
}


}

/// @nodoc
class $ApplicationDetailsStateCopyWith<$Res>  {
$ApplicationDetailsStateCopyWith(ApplicationDetailsState _, $Res Function(ApplicationDetailsState) __);
}


/// Adds pattern-matching-related methods to [ApplicationDetailsState].
extension ApplicationDetailsStatePatterns on ApplicationDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ApplicationDetailsLoading value)?  loading,TResult Function( ApplicationDetailsLoaded value)?  loaded,TResult Function( ApplicationDetailsNotFound value)?  notFound,TResult Function( ApplicationDetailsFailure value)?  failure,TResult Function( ApplicationDetailsOffline value)?  offline,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ApplicationDetailsLoading() when loading != null:
return loading(_that);case ApplicationDetailsLoaded() when loaded != null:
return loaded(_that);case ApplicationDetailsNotFound() when notFound != null:
return notFound(_that);case ApplicationDetailsFailure() when failure != null:
return failure(_that);case ApplicationDetailsOffline() when offline != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ApplicationDetailsLoading value)  loading,required TResult Function( ApplicationDetailsLoaded value)  loaded,required TResult Function( ApplicationDetailsNotFound value)  notFound,required TResult Function( ApplicationDetailsFailure value)  failure,required TResult Function( ApplicationDetailsOffline value)  offline,}){
final _that = this;
switch (_that) {
case ApplicationDetailsLoading():
return loading(_that);case ApplicationDetailsLoaded():
return loaded(_that);case ApplicationDetailsNotFound():
return notFound(_that);case ApplicationDetailsFailure():
return failure(_that);case ApplicationDetailsOffline():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ApplicationDetailsLoading value)?  loading,TResult? Function( ApplicationDetailsLoaded value)?  loaded,TResult? Function( ApplicationDetailsNotFound value)?  notFound,TResult? Function( ApplicationDetailsFailure value)?  failure,TResult? Function( ApplicationDetailsOffline value)?  offline,}){
final _that = this;
switch (_that) {
case ApplicationDetailsLoading() when loading != null:
return loading(_that);case ApplicationDetailsLoaded() when loaded != null:
return loaded(_that);case ApplicationDetailsNotFound() when notFound != null:
return notFound(_that);case ApplicationDetailsFailure() when failure != null:
return failure(_that);case ApplicationDetailsOffline() when offline != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( ApplicationDetails details,  ApplicationLabels? labels,  List<UniversityRowInfo>? rows)?  loaded,TResult Function()?  notFound,TResult Function( Failure failure)?  failure,TResult Function()?  offline,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ApplicationDetailsLoading() when loading != null:
return loading();case ApplicationDetailsLoaded() when loaded != null:
return loaded(_that.details,_that.labels,_that.rows);case ApplicationDetailsNotFound() when notFound != null:
return notFound();case ApplicationDetailsFailure() when failure != null:
return failure(_that.failure);case ApplicationDetailsOffline() when offline != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( ApplicationDetails details,  ApplicationLabels? labels,  List<UniversityRowInfo>? rows)  loaded,required TResult Function()  notFound,required TResult Function( Failure failure)  failure,required TResult Function()  offline,}) {final _that = this;
switch (_that) {
case ApplicationDetailsLoading():
return loading();case ApplicationDetailsLoaded():
return loaded(_that.details,_that.labels,_that.rows);case ApplicationDetailsNotFound():
return notFound();case ApplicationDetailsFailure():
return failure(_that.failure);case ApplicationDetailsOffline():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( ApplicationDetails details,  ApplicationLabels? labels,  List<UniversityRowInfo>? rows)?  loaded,TResult? Function()?  notFound,TResult? Function( Failure failure)?  failure,TResult? Function()?  offline,}) {final _that = this;
switch (_that) {
case ApplicationDetailsLoading() when loading != null:
return loading();case ApplicationDetailsLoaded() when loaded != null:
return loaded(_that.details,_that.labels,_that.rows);case ApplicationDetailsNotFound() when notFound != null:
return notFound();case ApplicationDetailsFailure() when failure != null:
return failure(_that.failure);case ApplicationDetailsOffline() when offline != null:
return offline();case _:
  return null;

}
}

}

/// @nodoc


class ApplicationDetailsLoading implements ApplicationDetailsState {
  const ApplicationDetailsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationDetailsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApplicationDetailsState.loading()';
}


}




/// @nodoc


class ApplicationDetailsLoaded implements ApplicationDetailsState {
  const ApplicationDetailsLoaded({required this.details, this.labels, final  List<UniversityRowInfo>? rows}): _rows = rows;
  

 final  ApplicationDetails details;
 final  ApplicationLabels? labels;
 final  List<UniversityRowInfo>? _rows;
 List<UniversityRowInfo>? get rows {
  final value = _rows;
  if (value == null) return null;
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ApplicationDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplicationDetailsLoadedCopyWith<ApplicationDetailsLoaded> get copyWith => _$ApplicationDetailsLoadedCopyWithImpl<ApplicationDetailsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationDetailsLoaded&&(identical(other.details, details) || other.details == details)&&(identical(other.labels, labels) || other.labels == labels)&&const DeepCollectionEquality().equals(other._rows, _rows));
}


@override
int get hashCode => Object.hash(runtimeType,details,labels,const DeepCollectionEquality().hash(_rows));

@override
String toString() {
  return 'ApplicationDetailsState.loaded(details: $details, labels: $labels, rows: $rows)';
}


}

/// @nodoc
abstract mixin class $ApplicationDetailsLoadedCopyWith<$Res> implements $ApplicationDetailsStateCopyWith<$Res> {
  factory $ApplicationDetailsLoadedCopyWith(ApplicationDetailsLoaded value, $Res Function(ApplicationDetailsLoaded) _then) = _$ApplicationDetailsLoadedCopyWithImpl;
@useResult
$Res call({
 ApplicationDetails details, ApplicationLabels? labels, List<UniversityRowInfo>? rows
});




}
/// @nodoc
class _$ApplicationDetailsLoadedCopyWithImpl<$Res>
    implements $ApplicationDetailsLoadedCopyWith<$Res> {
  _$ApplicationDetailsLoadedCopyWithImpl(this._self, this._then);

  final ApplicationDetailsLoaded _self;
  final $Res Function(ApplicationDetailsLoaded) _then;

/// Create a copy of ApplicationDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? details = null,Object? labels = freezed,Object? rows = freezed,}) {
  return _then(ApplicationDetailsLoaded(
details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as ApplicationDetails,labels: freezed == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as ApplicationLabels?,rows: freezed == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<UniversityRowInfo>?,
  ));
}


}

/// @nodoc


class ApplicationDetailsNotFound implements ApplicationDetailsState {
  const ApplicationDetailsNotFound();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationDetailsNotFound);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApplicationDetailsState.notFound()';
}


}




/// @nodoc


class ApplicationDetailsFailure implements ApplicationDetailsState {
  const ApplicationDetailsFailure(this.failure);
  

 final  Failure failure;

/// Create a copy of ApplicationDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplicationDetailsFailureCopyWith<ApplicationDetailsFailure> get copyWith => _$ApplicationDetailsFailureCopyWithImpl<ApplicationDetailsFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationDetailsFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'ApplicationDetailsState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ApplicationDetailsFailureCopyWith<$Res> implements $ApplicationDetailsStateCopyWith<$Res> {
  factory $ApplicationDetailsFailureCopyWith(ApplicationDetailsFailure value, $Res Function(ApplicationDetailsFailure) _then) = _$ApplicationDetailsFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$ApplicationDetailsFailureCopyWithImpl<$Res>
    implements $ApplicationDetailsFailureCopyWith<$Res> {
  _$ApplicationDetailsFailureCopyWithImpl(this._self, this._then);

  final ApplicationDetailsFailure _self;
  final $Res Function(ApplicationDetailsFailure) _then;

/// Create a copy of ApplicationDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ApplicationDetailsFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of ApplicationDetailsState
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


class ApplicationDetailsOffline implements ApplicationDetailsState {
  const ApplicationDetailsOffline();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationDetailsOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApplicationDetailsState.offline()';
}


}




// dart format on
