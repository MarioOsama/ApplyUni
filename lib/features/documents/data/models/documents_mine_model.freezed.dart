// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'documents_mine_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DocumentsMineModel {

 bool get complete; int? get maxAttachments; List<DocumentSlotModel> get documents;
/// Create a copy of DocumentsMineModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentsMineModelCopyWith<DocumentsMineModel> get copyWith => _$DocumentsMineModelCopyWithImpl<DocumentsMineModel>(this as DocumentsMineModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentsMineModel&&(identical(other.complete, complete) || other.complete == complete)&&(identical(other.maxAttachments, maxAttachments) || other.maxAttachments == maxAttachments)&&const DeepCollectionEquality().equals(other.documents, documents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,complete,maxAttachments,const DeepCollectionEquality().hash(documents));



}

/// @nodoc
abstract mixin class $DocumentsMineModelCopyWith<$Res>  {
  factory $DocumentsMineModelCopyWith(DocumentsMineModel value, $Res Function(DocumentsMineModel) _then) = _$DocumentsMineModelCopyWithImpl;
@useResult
$Res call({
 bool complete, int? maxAttachments, List<DocumentSlotModel> documents
});




}
/// @nodoc
class _$DocumentsMineModelCopyWithImpl<$Res>
    implements $DocumentsMineModelCopyWith<$Res> {
  _$DocumentsMineModelCopyWithImpl(this._self, this._then);

  final DocumentsMineModel _self;
  final $Res Function(DocumentsMineModel) _then;

/// Create a copy of DocumentsMineModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? complete = null,Object? maxAttachments = freezed,Object? documents = null,}) {
  return _then(_self.copyWith(
complete: null == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as bool,maxAttachments: freezed == maxAttachments ? _self.maxAttachments : maxAttachments // ignore: cast_nullable_to_non_nullable
as int?,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<DocumentSlotModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentsMineModel].
extension DocumentsMineModelPatterns on DocumentsMineModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentsMineModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentsMineModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentsMineModel value)  $default,){
final _that = this;
switch (_that) {
case _DocumentsMineModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentsMineModel value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentsMineModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool complete,  int? maxAttachments,  List<DocumentSlotModel> documents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentsMineModel() when $default != null:
return $default(_that.complete,_that.maxAttachments,_that.documents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool complete,  int? maxAttachments,  List<DocumentSlotModel> documents)  $default,) {final _that = this;
switch (_that) {
case _DocumentsMineModel():
return $default(_that.complete,_that.maxAttachments,_that.documents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool complete,  int? maxAttachments,  List<DocumentSlotModel> documents)?  $default,) {final _that = this;
switch (_that) {
case _DocumentsMineModel() when $default != null:
return $default(_that.complete,_that.maxAttachments,_that.documents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _DocumentsMineModel extends DocumentsMineModel {
  const _DocumentsMineModel({this.complete = false, this.maxAttachments, final  List<DocumentSlotModel> documents = const <DocumentSlotModel>[]}): _documents = documents,super._();
  factory _DocumentsMineModel.fromJson(Map<String, dynamic> json) => _$DocumentsMineModelFromJson(json);

@override@JsonKey() final  bool complete;
@override final  int? maxAttachments;
 final  List<DocumentSlotModel> _documents;
@override@JsonKey() List<DocumentSlotModel> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}


/// Create a copy of DocumentsMineModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentsMineModelCopyWith<_DocumentsMineModel> get copyWith => __$DocumentsMineModelCopyWithImpl<_DocumentsMineModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentsMineModel&&(identical(other.complete, complete) || other.complete == complete)&&(identical(other.maxAttachments, maxAttachments) || other.maxAttachments == maxAttachments)&&const DeepCollectionEquality().equals(other._documents, _documents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,complete,maxAttachments,const DeepCollectionEquality().hash(_documents));



}

/// @nodoc
abstract mixin class _$DocumentsMineModelCopyWith<$Res> implements $DocumentsMineModelCopyWith<$Res> {
  factory _$DocumentsMineModelCopyWith(_DocumentsMineModel value, $Res Function(_DocumentsMineModel) _then) = __$DocumentsMineModelCopyWithImpl;
@override @useResult
$Res call({
 bool complete, int? maxAttachments, List<DocumentSlotModel> documents
});




}
/// @nodoc
class __$DocumentsMineModelCopyWithImpl<$Res>
    implements _$DocumentsMineModelCopyWith<$Res> {
  __$DocumentsMineModelCopyWithImpl(this._self, this._then);

  final _DocumentsMineModel _self;
  final $Res Function(_DocumentsMineModel) _then;

/// Create a copy of DocumentsMineModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? complete = null,Object? maxAttachments = freezed,Object? documents = null,}) {
  return _then(_DocumentsMineModel(
complete: null == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as bool,maxAttachments: freezed == maxAttachments ? _self.maxAttachments : maxAttachments // ignore: cast_nullable_to_non_nullable
as int?,documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<DocumentSlotModel>,
  ));
}


}

// dart format on
