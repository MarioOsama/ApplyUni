// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'programme_page_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProgrammePageModel {

 List<ProgrammeModel> get items; int get page; int get perPage; int get total; int get lastPage;
/// Create a copy of ProgrammePageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgrammePageModelCopyWith<ProgrammePageModel> get copyWith => _$ProgrammePageModelCopyWithImpl<ProgrammePageModel>(this as ProgrammePageModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgrammePageModel&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.total, total) || other.total == total)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,perPage,total,lastPage);

@override
String toString() {
  return 'ProgrammePageModel(items: $items, page: $page, perPage: $perPage, total: $total, lastPage: $lastPage)';
}


}

/// @nodoc
abstract mixin class $ProgrammePageModelCopyWith<$Res>  {
  factory $ProgrammePageModelCopyWith(ProgrammePageModel value, $Res Function(ProgrammePageModel) _then) = _$ProgrammePageModelCopyWithImpl;
@useResult
$Res call({
 List<ProgrammeModel> items, int page, int perPage, int total, int lastPage
});




}
/// @nodoc
class _$ProgrammePageModelCopyWithImpl<$Res>
    implements $ProgrammePageModelCopyWith<$Res> {
  _$ProgrammePageModelCopyWithImpl(this._self, this._then);

  final ProgrammePageModel _self;
  final $Res Function(ProgrammePageModel) _then;

/// Create a copy of ProgrammePageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? perPage = null,Object? total = null,Object? lastPage = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ProgrammeModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,perPage: null == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,lastPage: null == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProgrammePageModel].
extension ProgrammePageModelPatterns on ProgrammePageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgrammePageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgrammePageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgrammePageModel value)  $default,){
final _that = this;
switch (_that) {
case _ProgrammePageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgrammePageModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProgrammePageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ProgrammeModel> items,  int page,  int perPage,  int total,  int lastPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgrammePageModel() when $default != null:
return $default(_that.items,_that.page,_that.perPage,_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ProgrammeModel> items,  int page,  int perPage,  int total,  int lastPage)  $default,) {final _that = this;
switch (_that) {
case _ProgrammePageModel():
return $default(_that.items,_that.page,_that.perPage,_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ProgrammeModel> items,  int page,  int perPage,  int total,  int lastPage)?  $default,) {final _that = this;
switch (_that) {
case _ProgrammePageModel() when $default != null:
return $default(_that.items,_that.page,_that.perPage,_that.total,_that.lastPage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ProgrammePageModel extends ProgrammePageModel {
  const _ProgrammePageModel({required final  List<ProgrammeModel> items, required this.page, required this.perPage, required this.total, required this.lastPage}): _items = items,super._();
  factory _ProgrammePageModel.fromJson(Map<String, dynamic> json) => _$ProgrammePageModelFromJson(json);

 final  List<ProgrammeModel> _items;
@override List<ProgrammeModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int perPage;
@override final  int total;
@override final  int lastPage;

/// Create a copy of ProgrammePageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgrammePageModelCopyWith<_ProgrammePageModel> get copyWith => __$ProgrammePageModelCopyWithImpl<_ProgrammePageModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgrammePageModel&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.total, total) || other.total == total)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,perPage,total,lastPage);

@override
String toString() {
  return 'ProgrammePageModel(items: $items, page: $page, perPage: $perPage, total: $total, lastPage: $lastPage)';
}


}

/// @nodoc
abstract mixin class _$ProgrammePageModelCopyWith<$Res> implements $ProgrammePageModelCopyWith<$Res> {
  factory _$ProgrammePageModelCopyWith(_ProgrammePageModel value, $Res Function(_ProgrammePageModel) _then) = __$ProgrammePageModelCopyWithImpl;
@override @useResult
$Res call({
 List<ProgrammeModel> items, int page, int perPage, int total, int lastPage
});




}
/// @nodoc
class __$ProgrammePageModelCopyWithImpl<$Res>
    implements _$ProgrammePageModelCopyWith<$Res> {
  __$ProgrammePageModelCopyWithImpl(this._self, this._then);

  final _ProgrammePageModel _self;
  final $Res Function(_ProgrammePageModel) _then;

/// Create a copy of ProgrammePageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? perPage = null,Object? total = null,Object? lastPage = null,}) {
  return _then(_ProgrammePageModel(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ProgrammeModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,perPage: null == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,lastPage: null == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
