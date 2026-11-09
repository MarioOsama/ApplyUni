// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'university_programmes_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UniversityProgrammesState {

 CatalogueStatus get status; University? get university; List<Level> get levels; int? get levelId; List<Programme> get items; int get page; int get lastPage; int get total; NextPageStatus get nextPageStatus; Failure? get failure; Failure? get refreshFailure;
/// Create a copy of UniversityProgrammesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversityProgrammesStateCopyWith<UniversityProgrammesState> get copyWith => _$UniversityProgrammesStateCopyWithImpl<UniversityProgrammesState>(this as UniversityProgrammesState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityProgrammesState&&(identical(other.status, status) || other.status == status)&&(identical(other.university, university) || other.university == university)&&const DeepCollectionEquality().equals(other.levels, levels)&&(identical(other.levelId, levelId) || other.levelId == levelId)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.total, total) || other.total == total)&&(identical(other.nextPageStatus, nextPageStatus) || other.nextPageStatus == nextPageStatus)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,university,const DeepCollectionEquality().hash(levels),levelId,const DeepCollectionEquality().hash(items),page,lastPage,total,nextPageStatus,failure,refreshFailure);

@override
String toString() {
  return 'UniversityProgrammesState(status: $status, university: $university, levels: $levels, levelId: $levelId, items: $items, page: $page, lastPage: $lastPage, total: $total, nextPageStatus: $nextPageStatus, failure: $failure, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class $UniversityProgrammesStateCopyWith<$Res>  {
  factory $UniversityProgrammesStateCopyWith(UniversityProgrammesState value, $Res Function(UniversityProgrammesState) _then) = _$UniversityProgrammesStateCopyWithImpl;
@useResult
$Res call({
 CatalogueStatus status, University? university, List<Level> levels, int? levelId, List<Programme> items, int page, int lastPage, int total, NextPageStatus nextPageStatus, Failure? failure, Failure? refreshFailure
});


$FailureCopyWith<$Res>? get failure;$FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class _$UniversityProgrammesStateCopyWithImpl<$Res>
    implements $UniversityProgrammesStateCopyWith<$Res> {
  _$UniversityProgrammesStateCopyWithImpl(this._self, this._then);

  final UniversityProgrammesState _self;
  final $Res Function(UniversityProgrammesState) _then;

/// Create a copy of UniversityProgrammesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? university = freezed,Object? levels = null,Object? levelId = freezed,Object? items = null,Object? page = null,Object? lastPage = null,Object? total = null,Object? nextPageStatus = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,university: freezed == university ? _self.university : university // ignore: cast_nullable_to_non_nullable
as University?,levels: null == levels ? _self.levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,levelId: freezed == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Programme>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,lastPage: null == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,nextPageStatus: null == nextPageStatus ? _self.nextPageStatus : nextPageStatus // ignore: cast_nullable_to_non_nullable
as NextPageStatus,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of UniversityProgrammesState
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
}/// Create a copy of UniversityProgrammesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get refreshFailure {
    if (_self.refreshFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.refreshFailure!, (value) {
    return _then(_self.copyWith(refreshFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [UniversityProgrammesState].
extension UniversityProgrammesStatePatterns on UniversityProgrammesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UniversityProgrammesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UniversityProgrammesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UniversityProgrammesState value)  $default,){
final _that = this;
switch (_that) {
case _UniversityProgrammesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UniversityProgrammesState value)?  $default,){
final _that = this;
switch (_that) {
case _UniversityProgrammesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogueStatus status,  University? university,  List<Level> levels,  int? levelId,  List<Programme> items,  int page,  int lastPage,  int total,  NextPageStatus nextPageStatus,  Failure? failure,  Failure? refreshFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UniversityProgrammesState() when $default != null:
return $default(_that.status,_that.university,_that.levels,_that.levelId,_that.items,_that.page,_that.lastPage,_that.total,_that.nextPageStatus,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogueStatus status,  University? university,  List<Level> levels,  int? levelId,  List<Programme> items,  int page,  int lastPage,  int total,  NextPageStatus nextPageStatus,  Failure? failure,  Failure? refreshFailure)  $default,) {final _that = this;
switch (_that) {
case _UniversityProgrammesState():
return $default(_that.status,_that.university,_that.levels,_that.levelId,_that.items,_that.page,_that.lastPage,_that.total,_that.nextPageStatus,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogueStatus status,  University? university,  List<Level> levels,  int? levelId,  List<Programme> items,  int page,  int lastPage,  int total,  NextPageStatus nextPageStatus,  Failure? failure,  Failure? refreshFailure)?  $default,) {final _that = this;
switch (_that) {
case _UniversityProgrammesState() when $default != null:
return $default(_that.status,_that.university,_that.levels,_that.levelId,_that.items,_that.page,_that.lastPage,_that.total,_that.nextPageStatus,_that.failure,_that.refreshFailure);case _:
  return null;

}
}

}

/// @nodoc


class _UniversityProgrammesState extends UniversityProgrammesState {
  const _UniversityProgrammesState({this.status = CatalogueStatus.loading, this.university, final  List<Level> levels = const <Level>[], this.levelId, final  List<Programme> items = const <Programme>[], this.page = 0, this.lastPage = 0, this.total = 0, this.nextPageStatus = NextPageStatus.idle, this.failure, this.refreshFailure}): _levels = levels,_items = items,super._();
  

@override@JsonKey() final  CatalogueStatus status;
@override final  University? university;
 final  List<Level> _levels;
@override@JsonKey() List<Level> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}

@override final  int? levelId;
 final  List<Programme> _items;
@override@JsonKey() List<Programme> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  int lastPage;
@override@JsonKey() final  int total;
@override@JsonKey() final  NextPageStatus nextPageStatus;
@override final  Failure? failure;
@override final  Failure? refreshFailure;

/// Create a copy of UniversityProgrammesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UniversityProgrammesStateCopyWith<_UniversityProgrammesState> get copyWith => __$UniversityProgrammesStateCopyWithImpl<_UniversityProgrammesState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UniversityProgrammesState&&(identical(other.status, status) || other.status == status)&&(identical(other.university, university) || other.university == university)&&const DeepCollectionEquality().equals(other._levels, _levels)&&(identical(other.levelId, levelId) || other.levelId == levelId)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.total, total) || other.total == total)&&(identical(other.nextPageStatus, nextPageStatus) || other.nextPageStatus == nextPageStatus)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,university,const DeepCollectionEquality().hash(_levels),levelId,const DeepCollectionEquality().hash(_items),page,lastPage,total,nextPageStatus,failure,refreshFailure);

@override
String toString() {
  return 'UniversityProgrammesState(status: $status, university: $university, levels: $levels, levelId: $levelId, items: $items, page: $page, lastPage: $lastPage, total: $total, nextPageStatus: $nextPageStatus, failure: $failure, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class _$UniversityProgrammesStateCopyWith<$Res> implements $UniversityProgrammesStateCopyWith<$Res> {
  factory _$UniversityProgrammesStateCopyWith(_UniversityProgrammesState value, $Res Function(_UniversityProgrammesState) _then) = __$UniversityProgrammesStateCopyWithImpl;
@override @useResult
$Res call({
 CatalogueStatus status, University? university, List<Level> levels, int? levelId, List<Programme> items, int page, int lastPage, int total, NextPageStatus nextPageStatus, Failure? failure, Failure? refreshFailure
});


@override $FailureCopyWith<$Res>? get failure;@override $FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class __$UniversityProgrammesStateCopyWithImpl<$Res>
    implements _$UniversityProgrammesStateCopyWith<$Res> {
  __$UniversityProgrammesStateCopyWithImpl(this._self, this._then);

  final _UniversityProgrammesState _self;
  final $Res Function(_UniversityProgrammesState) _then;

/// Create a copy of UniversityProgrammesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? university = freezed,Object? levels = null,Object? levelId = freezed,Object? items = null,Object? page = null,Object? lastPage = null,Object? total = null,Object? nextPageStatus = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_UniversityProgrammesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,university: freezed == university ? _self.university : university // ignore: cast_nullable_to_non_nullable
as University?,levels: null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,levelId: freezed == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Programme>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,lastPage: null == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,nextPageStatus: null == nextPageStatus ? _self.nextPageStatus : nextPageStatus // ignore: cast_nullable_to_non_nullable
as NextPageStatus,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of UniversityProgrammesState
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
}/// Create a copy of UniversityProgrammesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get refreshFailure {
    if (_self.refreshFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.refreshFailure!, (value) {
    return _then(_self.copyWith(refreshFailure: value));
  });
}
}

// dart format on
