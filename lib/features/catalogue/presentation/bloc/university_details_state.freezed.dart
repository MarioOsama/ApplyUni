// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'university_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProgrammesSection {

 CatalogueStatus get status; int? get levelId; List<Programme> get items; int get total; Failure? get failure;
/// Create a copy of ProgrammesSection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgrammesSectionCopyWith<ProgrammesSection> get copyWith => _$ProgrammesSectionCopyWithImpl<ProgrammesSection>(this as ProgrammesSection, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgrammesSection&&(identical(other.status, status) || other.status == status)&&(identical(other.levelId, levelId) || other.levelId == levelId)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.total, total) || other.total == total)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,status,levelId,const DeepCollectionEquality().hash(items),total,failure);

@override
String toString() {
  return 'ProgrammesSection(status: $status, levelId: $levelId, items: $items, total: $total, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ProgrammesSectionCopyWith<$Res>  {
  factory $ProgrammesSectionCopyWith(ProgrammesSection value, $Res Function(ProgrammesSection) _then) = _$ProgrammesSectionCopyWithImpl;
@useResult
$Res call({
 CatalogueStatus status, int? levelId, List<Programme> items, int total, Failure? failure
});


$FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ProgrammesSectionCopyWithImpl<$Res>
    implements $ProgrammesSectionCopyWith<$Res> {
  _$ProgrammesSectionCopyWithImpl(this._self, this._then);

  final ProgrammesSection _self;
  final $Res Function(ProgrammesSection) _then;

/// Create a copy of ProgrammesSection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? levelId = freezed,Object? items = null,Object? total = null,Object? failure = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,levelId: freezed == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Programme>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of ProgrammesSection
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


/// Adds pattern-matching-related methods to [ProgrammesSection].
extension ProgrammesSectionPatterns on ProgrammesSection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgrammesSection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgrammesSection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgrammesSection value)  $default,){
final _that = this;
switch (_that) {
case _ProgrammesSection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgrammesSection value)?  $default,){
final _that = this;
switch (_that) {
case _ProgrammesSection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogueStatus status,  int? levelId,  List<Programme> items,  int total,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgrammesSection() when $default != null:
return $default(_that.status,_that.levelId,_that.items,_that.total,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogueStatus status,  int? levelId,  List<Programme> items,  int total,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _ProgrammesSection():
return $default(_that.status,_that.levelId,_that.items,_that.total,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogueStatus status,  int? levelId,  List<Programme> items,  int total,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ProgrammesSection() when $default != null:
return $default(_that.status,_that.levelId,_that.items,_that.total,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ProgrammesSection implements ProgrammesSection {
  const _ProgrammesSection({this.status = CatalogueStatus.loading, this.levelId, final  List<Programme> items = const <Programme>[], this.total = 0, this.failure}): _items = items;
  

@override@JsonKey() final  CatalogueStatus status;
@override final  int? levelId;
 final  List<Programme> _items;
@override@JsonKey() List<Programme> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  int total;
@override final  Failure? failure;

/// Create a copy of ProgrammesSection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgrammesSectionCopyWith<_ProgrammesSection> get copyWith => __$ProgrammesSectionCopyWithImpl<_ProgrammesSection>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgrammesSection&&(identical(other.status, status) || other.status == status)&&(identical(other.levelId, levelId) || other.levelId == levelId)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,status,levelId,const DeepCollectionEquality().hash(_items),total,failure);

@override
String toString() {
  return 'ProgrammesSection(status: $status, levelId: $levelId, items: $items, total: $total, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ProgrammesSectionCopyWith<$Res> implements $ProgrammesSectionCopyWith<$Res> {
  factory _$ProgrammesSectionCopyWith(_ProgrammesSection value, $Res Function(_ProgrammesSection) _then) = __$ProgrammesSectionCopyWithImpl;
@override @useResult
$Res call({
 CatalogueStatus status, int? levelId, List<Programme> items, int total, Failure? failure
});


@override $FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ProgrammesSectionCopyWithImpl<$Res>
    implements _$ProgrammesSectionCopyWith<$Res> {
  __$ProgrammesSectionCopyWithImpl(this._self, this._then);

  final _ProgrammesSection _self;
  final $Res Function(_ProgrammesSection) _then;

/// Create a copy of ProgrammesSection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? levelId = freezed,Object? items = null,Object? total = null,Object? failure = freezed,}) {
  return _then(_ProgrammesSection(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,levelId: freezed == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Programme>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of ProgrammesSection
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

/// @nodoc
mixin _$UniversityDetailsState {

 CatalogueStatus get status; University? get university; List<Level> get levels; ProgrammesSection get section; Failure? get failure; Failure? get refreshFailure;
/// Create a copy of UniversityDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversityDetailsStateCopyWith<UniversityDetailsState> get copyWith => _$UniversityDetailsStateCopyWithImpl<UniversityDetailsState>(this as UniversityDetailsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityDetailsState&&(identical(other.status, status) || other.status == status)&&(identical(other.university, university) || other.university == university)&&const DeepCollectionEquality().equals(other.levels, levels)&&(identical(other.section, section) || other.section == section)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,university,const DeepCollectionEquality().hash(levels),section,failure,refreshFailure);

@override
String toString() {
  return 'UniversityDetailsState(status: $status, university: $university, levels: $levels, section: $section, failure: $failure, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class $UniversityDetailsStateCopyWith<$Res>  {
  factory $UniversityDetailsStateCopyWith(UniversityDetailsState value, $Res Function(UniversityDetailsState) _then) = _$UniversityDetailsStateCopyWithImpl;
@useResult
$Res call({
 CatalogueStatus status, University? university, List<Level> levels, ProgrammesSection section, Failure? failure, Failure? refreshFailure
});


$ProgrammesSectionCopyWith<$Res> get section;$FailureCopyWith<$Res>? get failure;$FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class _$UniversityDetailsStateCopyWithImpl<$Res>
    implements $UniversityDetailsStateCopyWith<$Res> {
  _$UniversityDetailsStateCopyWithImpl(this._self, this._then);

  final UniversityDetailsState _self;
  final $Res Function(UniversityDetailsState) _then;

/// Create a copy of UniversityDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? university = freezed,Object? levels = null,Object? section = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,university: freezed == university ? _self.university : university // ignore: cast_nullable_to_non_nullable
as University?,levels: null == levels ? _self.levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as ProgrammesSection,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of UniversityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProgrammesSectionCopyWith<$Res> get section {
  
  return $ProgrammesSectionCopyWith<$Res>(_self.section, (value) {
    return _then(_self.copyWith(section: value));
  });
}/// Create a copy of UniversityDetailsState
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
}/// Create a copy of UniversityDetailsState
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


/// Adds pattern-matching-related methods to [UniversityDetailsState].
extension UniversityDetailsStatePatterns on UniversityDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UniversityDetailsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UniversityDetailsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UniversityDetailsState value)  $default,){
final _that = this;
switch (_that) {
case _UniversityDetailsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UniversityDetailsState value)?  $default,){
final _that = this;
switch (_that) {
case _UniversityDetailsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogueStatus status,  University? university,  List<Level> levels,  ProgrammesSection section,  Failure? failure,  Failure? refreshFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UniversityDetailsState() when $default != null:
return $default(_that.status,_that.university,_that.levels,_that.section,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogueStatus status,  University? university,  List<Level> levels,  ProgrammesSection section,  Failure? failure,  Failure? refreshFailure)  $default,) {final _that = this;
switch (_that) {
case _UniversityDetailsState():
return $default(_that.status,_that.university,_that.levels,_that.section,_that.failure,_that.refreshFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogueStatus status,  University? university,  List<Level> levels,  ProgrammesSection section,  Failure? failure,  Failure? refreshFailure)?  $default,) {final _that = this;
switch (_that) {
case _UniversityDetailsState() when $default != null:
return $default(_that.status,_that.university,_that.levels,_that.section,_that.failure,_that.refreshFailure);case _:
  return null;

}
}

}

/// @nodoc


class _UniversityDetailsState implements UniversityDetailsState {
  const _UniversityDetailsState({this.status = CatalogueStatus.loading, this.university, final  List<Level> levels = const <Level>[], this.section = const ProgrammesSection(), this.failure, this.refreshFailure}): _levels = levels;
  

@override@JsonKey() final  CatalogueStatus status;
@override final  University? university;
 final  List<Level> _levels;
@override@JsonKey() List<Level> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}

@override@JsonKey() final  ProgrammesSection section;
@override final  Failure? failure;
@override final  Failure? refreshFailure;

/// Create a copy of UniversityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UniversityDetailsStateCopyWith<_UniversityDetailsState> get copyWith => __$UniversityDetailsStateCopyWithImpl<_UniversityDetailsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UniversityDetailsState&&(identical(other.status, status) || other.status == status)&&(identical(other.university, university) || other.university == university)&&const DeepCollectionEquality().equals(other._levels, _levels)&&(identical(other.section, section) || other.section == section)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure));
}


@override
int get hashCode => Object.hash(runtimeType,status,university,const DeepCollectionEquality().hash(_levels),section,failure,refreshFailure);

@override
String toString() {
  return 'UniversityDetailsState(status: $status, university: $university, levels: $levels, section: $section, failure: $failure, refreshFailure: $refreshFailure)';
}


}

/// @nodoc
abstract mixin class _$UniversityDetailsStateCopyWith<$Res> implements $UniversityDetailsStateCopyWith<$Res> {
  factory _$UniversityDetailsStateCopyWith(_UniversityDetailsState value, $Res Function(_UniversityDetailsState) _then) = __$UniversityDetailsStateCopyWithImpl;
@override @useResult
$Res call({
 CatalogueStatus status, University? university, List<Level> levels, ProgrammesSection section, Failure? failure, Failure? refreshFailure
});


@override $ProgrammesSectionCopyWith<$Res> get section;@override $FailureCopyWith<$Res>? get failure;@override $FailureCopyWith<$Res>? get refreshFailure;

}
/// @nodoc
class __$UniversityDetailsStateCopyWithImpl<$Res>
    implements _$UniversityDetailsStateCopyWith<$Res> {
  __$UniversityDetailsStateCopyWithImpl(this._self, this._then);

  final _UniversityDetailsState _self;
  final $Res Function(_UniversityDetailsState) _then;

/// Create a copy of UniversityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? university = freezed,Object? levels = null,Object? section = null,Object? failure = freezed,Object? refreshFailure = freezed,}) {
  return _then(_UniversityDetailsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CatalogueStatus,university: freezed == university ? _self.university : university // ignore: cast_nullable_to_non_nullable
as University?,levels: null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<Level>,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as ProgrammesSection,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of UniversityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProgrammesSectionCopyWith<$Res> get section {
  
  return $ProgrammesSectionCopyWith<$Res>(_self.section, (value) {
    return _then(_self.copyWith(section: value));
  });
}/// Create a copy of UniversityDetailsState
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
}/// Create a copy of UniversityDetailsState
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
