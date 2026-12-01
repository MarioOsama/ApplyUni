// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'uploaded_document_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UploadedDocumentModel {

 String get type; List<DocumentFileModel> get files;
/// Create a copy of UploadedDocumentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadedDocumentModelCopyWith<UploadedDocumentModel> get copyWith => _$UploadedDocumentModelCopyWithImpl<UploadedDocumentModel>(this as UploadedDocumentModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadedDocumentModel&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.files, files));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,const DeepCollectionEquality().hash(files));



}

/// @nodoc
abstract mixin class $UploadedDocumentModelCopyWith<$Res>  {
  factory $UploadedDocumentModelCopyWith(UploadedDocumentModel value, $Res Function(UploadedDocumentModel) _then) = _$UploadedDocumentModelCopyWithImpl;
@useResult
$Res call({
 String type, List<DocumentFileModel> files
});




}
/// @nodoc
class _$UploadedDocumentModelCopyWithImpl<$Res>
    implements $UploadedDocumentModelCopyWith<$Res> {
  _$UploadedDocumentModelCopyWithImpl(this._self, this._then);

  final UploadedDocumentModel _self;
  final $Res Function(UploadedDocumentModel) _then;

/// Create a copy of UploadedDocumentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? files = null,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,files: null == files ? _self.files : files // ignore: cast_nullable_to_non_nullable
as List<DocumentFileModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadedDocumentModel].
extension UploadedDocumentModelPatterns on UploadedDocumentModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadedDocumentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadedDocumentModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadedDocumentModel value)  $default,){
final _that = this;
switch (_that) {
case _UploadedDocumentModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadedDocumentModel value)?  $default,){
final _that = this;
switch (_that) {
case _UploadedDocumentModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  List<DocumentFileModel> files)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadedDocumentModel() when $default != null:
return $default(_that.type,_that.files);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  List<DocumentFileModel> files)  $default,) {final _that = this;
switch (_that) {
case _UploadedDocumentModel():
return $default(_that.type,_that.files);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  List<DocumentFileModel> files)?  $default,) {final _that = this;
switch (_that) {
case _UploadedDocumentModel() when $default != null:
return $default(_that.type,_that.files);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _UploadedDocumentModel extends UploadedDocumentModel {
  const _UploadedDocumentModel({required this.type, final  List<DocumentFileModel> files = const <DocumentFileModel>[]}): _files = files,super._();
  factory _UploadedDocumentModel.fromJson(Map<String, dynamic> json) => _$UploadedDocumentModelFromJson(json);

@override final  String type;
 final  List<DocumentFileModel> _files;
@override@JsonKey() List<DocumentFileModel> get files {
  if (_files is EqualUnmodifiableListView) return _files;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_files);
}


/// Create a copy of UploadedDocumentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadedDocumentModelCopyWith<_UploadedDocumentModel> get copyWith => __$UploadedDocumentModelCopyWithImpl<_UploadedDocumentModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadedDocumentModel&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other._files, _files));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,const DeepCollectionEquality().hash(_files));



}

/// @nodoc
abstract mixin class _$UploadedDocumentModelCopyWith<$Res> implements $UploadedDocumentModelCopyWith<$Res> {
  factory _$UploadedDocumentModelCopyWith(_UploadedDocumentModel value, $Res Function(_UploadedDocumentModel) _then) = __$UploadedDocumentModelCopyWithImpl;
@override @useResult
$Res call({
 String type, List<DocumentFileModel> files
});




}
/// @nodoc
class __$UploadedDocumentModelCopyWithImpl<$Res>
    implements _$UploadedDocumentModelCopyWith<$Res> {
  __$UploadedDocumentModelCopyWithImpl(this._self, this._then);

  final _UploadedDocumentModel _self;
  final $Res Function(_UploadedDocumentModel) _then;

/// Create a copy of UploadedDocumentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? files = null,}) {
  return _then(_UploadedDocumentModel(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,files: null == files ? _self._files : files // ignore: cast_nullable_to_non_nullable
as List<DocumentFileModel>,
  ));
}


}

// dart format on
