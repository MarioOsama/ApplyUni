// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document_preview_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentPreviewState {

 bool get captured; bool get deleting;
/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreviewStateCopyWith<DocumentPreviewState> get copyWith => _$DocumentPreviewStateCopyWithImpl<DocumentPreviewState>(this as DocumentPreviewState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreviewState&&(identical(other.captured, captured) || other.captured == captured)&&(identical(other.deleting, deleting) || other.deleting == deleting));
}


@override
int get hashCode => Object.hash(runtimeType,captured,deleting);



}

/// @nodoc
abstract mixin class $DocumentPreviewStateCopyWith<$Res>  {
  factory $DocumentPreviewStateCopyWith(DocumentPreviewState value, $Res Function(DocumentPreviewState) _then) = _$DocumentPreviewStateCopyWithImpl;
@useResult
$Res call({
 bool captured, bool deleting
});




}
/// @nodoc
class _$DocumentPreviewStateCopyWithImpl<$Res>
    implements $DocumentPreviewStateCopyWith<$Res> {
  _$DocumentPreviewStateCopyWithImpl(this._self, this._then);

  final DocumentPreviewState _self;
  final $Res Function(DocumentPreviewState) _then;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? captured = null,Object? deleting = null,}) {
  return _then(_self.copyWith(
captured: null == captured ? _self.captured : captured // ignore: cast_nullable_to_non_nullable
as bool,deleting: null == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentPreviewState].
extension DocumentPreviewStatePatterns on DocumentPreviewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DocumentPreviewOpening value)?  opening,TResult Function( DocumentPreviewImage value)?  image,TResult Function( DocumentPreviewPdf value)?  pdf,TResult Function( DocumentPreviewCannotShow value)?  cannotShow,TResult Function( DocumentPreviewFailure value)?  failure,TResult Function( DocumentPreviewOffline value)?  offline,TResult Function( DocumentPreviewNotFound value)?  notFound,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DocumentPreviewOpening() when opening != null:
return opening(_that);case DocumentPreviewImage() when image != null:
return image(_that);case DocumentPreviewPdf() when pdf != null:
return pdf(_that);case DocumentPreviewCannotShow() when cannotShow != null:
return cannotShow(_that);case DocumentPreviewFailure() when failure != null:
return failure(_that);case DocumentPreviewOffline() when offline != null:
return offline(_that);case DocumentPreviewNotFound() when notFound != null:
return notFound(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DocumentPreviewOpening value)  opening,required TResult Function( DocumentPreviewImage value)  image,required TResult Function( DocumentPreviewPdf value)  pdf,required TResult Function( DocumentPreviewCannotShow value)  cannotShow,required TResult Function( DocumentPreviewFailure value)  failure,required TResult Function( DocumentPreviewOffline value)  offline,required TResult Function( DocumentPreviewNotFound value)  notFound,}){
final _that = this;
switch (_that) {
case DocumentPreviewOpening():
return opening(_that);case DocumentPreviewImage():
return image(_that);case DocumentPreviewPdf():
return pdf(_that);case DocumentPreviewCannotShow():
return cannotShow(_that);case DocumentPreviewFailure():
return failure(_that);case DocumentPreviewOffline():
return offline(_that);case DocumentPreviewNotFound():
return notFound(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DocumentPreviewOpening value)?  opening,TResult? Function( DocumentPreviewImage value)?  image,TResult? Function( DocumentPreviewPdf value)?  pdf,TResult? Function( DocumentPreviewCannotShow value)?  cannotShow,TResult? Function( DocumentPreviewFailure value)?  failure,TResult? Function( DocumentPreviewOffline value)?  offline,TResult? Function( DocumentPreviewNotFound value)?  notFound,}){
final _that = this;
switch (_that) {
case DocumentPreviewOpening() when opening != null:
return opening(_that);case DocumentPreviewImage() when image != null:
return image(_that);case DocumentPreviewPdf() when pdf != null:
return pdf(_that);case DocumentPreviewCannotShow() when cannotShow != null:
return cannotShow(_that);case DocumentPreviewFailure() when failure != null:
return failure(_that);case DocumentPreviewOffline() when offline != null:
return offline(_that);case DocumentPreviewNotFound() when notFound != null:
return notFound(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool captured,  bool deleting)?  opening,TResult Function( Uint8List bytes,  bool captured,  bool deleting)?  image,TResult Function( Uint8List bytes,  int page,  int pages,  bool captured,  bool deleting)?  pdf,TResult Function( bool captured,  bool deleting)?  cannotShow,TResult Function( bool retryable,  bool captured,  bool deleting)?  failure,TResult Function( bool captured,  bool deleting)?  offline,TResult Function( bool captured,  bool deleting)?  notFound,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DocumentPreviewOpening() when opening != null:
return opening(_that.captured,_that.deleting);case DocumentPreviewImage() when image != null:
return image(_that.bytes,_that.captured,_that.deleting);case DocumentPreviewPdf() when pdf != null:
return pdf(_that.bytes,_that.page,_that.pages,_that.captured,_that.deleting);case DocumentPreviewCannotShow() when cannotShow != null:
return cannotShow(_that.captured,_that.deleting);case DocumentPreviewFailure() when failure != null:
return failure(_that.retryable,_that.captured,_that.deleting);case DocumentPreviewOffline() when offline != null:
return offline(_that.captured,_that.deleting);case DocumentPreviewNotFound() when notFound != null:
return notFound(_that.captured,_that.deleting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool captured,  bool deleting)  opening,required TResult Function( Uint8List bytes,  bool captured,  bool deleting)  image,required TResult Function( Uint8List bytes,  int page,  int pages,  bool captured,  bool deleting)  pdf,required TResult Function( bool captured,  bool deleting)  cannotShow,required TResult Function( bool retryable,  bool captured,  bool deleting)  failure,required TResult Function( bool captured,  bool deleting)  offline,required TResult Function( bool captured,  bool deleting)  notFound,}) {final _that = this;
switch (_that) {
case DocumentPreviewOpening():
return opening(_that.captured,_that.deleting);case DocumentPreviewImage():
return image(_that.bytes,_that.captured,_that.deleting);case DocumentPreviewPdf():
return pdf(_that.bytes,_that.page,_that.pages,_that.captured,_that.deleting);case DocumentPreviewCannotShow():
return cannotShow(_that.captured,_that.deleting);case DocumentPreviewFailure():
return failure(_that.retryable,_that.captured,_that.deleting);case DocumentPreviewOffline():
return offline(_that.captured,_that.deleting);case DocumentPreviewNotFound():
return notFound(_that.captured,_that.deleting);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool captured,  bool deleting)?  opening,TResult? Function( Uint8List bytes,  bool captured,  bool deleting)?  image,TResult? Function( Uint8List bytes,  int page,  int pages,  bool captured,  bool deleting)?  pdf,TResult? Function( bool captured,  bool deleting)?  cannotShow,TResult? Function( bool retryable,  bool captured,  bool deleting)?  failure,TResult? Function( bool captured,  bool deleting)?  offline,TResult? Function( bool captured,  bool deleting)?  notFound,}) {final _that = this;
switch (_that) {
case DocumentPreviewOpening() when opening != null:
return opening(_that.captured,_that.deleting);case DocumentPreviewImage() when image != null:
return image(_that.bytes,_that.captured,_that.deleting);case DocumentPreviewPdf() when pdf != null:
return pdf(_that.bytes,_that.page,_that.pages,_that.captured,_that.deleting);case DocumentPreviewCannotShow() when cannotShow != null:
return cannotShow(_that.captured,_that.deleting);case DocumentPreviewFailure() when failure != null:
return failure(_that.retryable,_that.captured,_that.deleting);case DocumentPreviewOffline() when offline != null:
return offline(_that.captured,_that.deleting);case DocumentPreviewNotFound() when notFound != null:
return notFound(_that.captured,_that.deleting);case _:
  return null;

}
}

}

/// @nodoc


class DocumentPreviewOpening extends DocumentPreviewState {
  const DocumentPreviewOpening({this.captured = false, this.deleting = false}): super._();
  

@override@JsonKey() final  bool captured;
@override@JsonKey() final  bool deleting;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreviewOpeningCopyWith<DocumentPreviewOpening> get copyWith => _$DocumentPreviewOpeningCopyWithImpl<DocumentPreviewOpening>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreviewOpening&&(identical(other.captured, captured) || other.captured == captured)&&(identical(other.deleting, deleting) || other.deleting == deleting));
}


@override
int get hashCode => Object.hash(runtimeType,captured,deleting);



}

/// @nodoc
abstract mixin class $DocumentPreviewOpeningCopyWith<$Res> implements $DocumentPreviewStateCopyWith<$Res> {
  factory $DocumentPreviewOpeningCopyWith(DocumentPreviewOpening value, $Res Function(DocumentPreviewOpening) _then) = _$DocumentPreviewOpeningCopyWithImpl;
@override @useResult
$Res call({
 bool captured, bool deleting
});




}
/// @nodoc
class _$DocumentPreviewOpeningCopyWithImpl<$Res>
    implements $DocumentPreviewOpeningCopyWith<$Res> {
  _$DocumentPreviewOpeningCopyWithImpl(this._self, this._then);

  final DocumentPreviewOpening _self;
  final $Res Function(DocumentPreviewOpening) _then;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? captured = null,Object? deleting = null,}) {
  return _then(DocumentPreviewOpening(
captured: null == captured ? _self.captured : captured // ignore: cast_nullable_to_non_nullable
as bool,deleting: null == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class DocumentPreviewImage extends DocumentPreviewState {
  const DocumentPreviewImage({required this.bytes, this.captured = false, this.deleting = false}): super._();
  

 final  Uint8List bytes;
@override@JsonKey() final  bool captured;
@override@JsonKey() final  bool deleting;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreviewImageCopyWith<DocumentPreviewImage> get copyWith => _$DocumentPreviewImageCopyWithImpl<DocumentPreviewImage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreviewImage&&const DeepCollectionEquality().equals(other.bytes, bytes)&&(identical(other.captured, captured) || other.captured == captured)&&(identical(other.deleting, deleting) || other.deleting == deleting));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(bytes),captured,deleting);



}

/// @nodoc
abstract mixin class $DocumentPreviewImageCopyWith<$Res> implements $DocumentPreviewStateCopyWith<$Res> {
  factory $DocumentPreviewImageCopyWith(DocumentPreviewImage value, $Res Function(DocumentPreviewImage) _then) = _$DocumentPreviewImageCopyWithImpl;
@override @useResult
$Res call({
 Uint8List bytes, bool captured, bool deleting
});




}
/// @nodoc
class _$DocumentPreviewImageCopyWithImpl<$Res>
    implements $DocumentPreviewImageCopyWith<$Res> {
  _$DocumentPreviewImageCopyWithImpl(this._self, this._then);

  final DocumentPreviewImage _self;
  final $Res Function(DocumentPreviewImage) _then;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bytes = null,Object? captured = null,Object? deleting = null,}) {
  return _then(DocumentPreviewImage(
bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,captured: null == captured ? _self.captured : captured // ignore: cast_nullable_to_non_nullable
as bool,deleting: null == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class DocumentPreviewPdf extends DocumentPreviewState {
  const DocumentPreviewPdf({required this.bytes, this.page = 1, this.pages = 0, this.captured = false, this.deleting = false}): super._();
  

 final  Uint8List bytes;
@JsonKey() final  int page;
@JsonKey() final  int pages;
@override@JsonKey() final  bool captured;
@override@JsonKey() final  bool deleting;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreviewPdfCopyWith<DocumentPreviewPdf> get copyWith => _$DocumentPreviewPdfCopyWithImpl<DocumentPreviewPdf>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreviewPdf&&const DeepCollectionEquality().equals(other.bytes, bytes)&&(identical(other.page, page) || other.page == page)&&(identical(other.pages, pages) || other.pages == pages)&&(identical(other.captured, captured) || other.captured == captured)&&(identical(other.deleting, deleting) || other.deleting == deleting));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(bytes),page,pages,captured,deleting);



}

/// @nodoc
abstract mixin class $DocumentPreviewPdfCopyWith<$Res> implements $DocumentPreviewStateCopyWith<$Res> {
  factory $DocumentPreviewPdfCopyWith(DocumentPreviewPdf value, $Res Function(DocumentPreviewPdf) _then) = _$DocumentPreviewPdfCopyWithImpl;
@override @useResult
$Res call({
 Uint8List bytes, int page, int pages, bool captured, bool deleting
});




}
/// @nodoc
class _$DocumentPreviewPdfCopyWithImpl<$Res>
    implements $DocumentPreviewPdfCopyWith<$Res> {
  _$DocumentPreviewPdfCopyWithImpl(this._self, this._then);

  final DocumentPreviewPdf _self;
  final $Res Function(DocumentPreviewPdf) _then;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bytes = null,Object? page = null,Object? pages = null,Object? captured = null,Object? deleting = null,}) {
  return _then(DocumentPreviewPdf(
bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as int,captured: null == captured ? _self.captured : captured // ignore: cast_nullable_to_non_nullable
as bool,deleting: null == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class DocumentPreviewCannotShow extends DocumentPreviewState {
  const DocumentPreviewCannotShow({this.captured = false, this.deleting = false}): super._();
  

@override@JsonKey() final  bool captured;
@override@JsonKey() final  bool deleting;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreviewCannotShowCopyWith<DocumentPreviewCannotShow> get copyWith => _$DocumentPreviewCannotShowCopyWithImpl<DocumentPreviewCannotShow>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreviewCannotShow&&(identical(other.captured, captured) || other.captured == captured)&&(identical(other.deleting, deleting) || other.deleting == deleting));
}


@override
int get hashCode => Object.hash(runtimeType,captured,deleting);



}

/// @nodoc
abstract mixin class $DocumentPreviewCannotShowCopyWith<$Res> implements $DocumentPreviewStateCopyWith<$Res> {
  factory $DocumentPreviewCannotShowCopyWith(DocumentPreviewCannotShow value, $Res Function(DocumentPreviewCannotShow) _then) = _$DocumentPreviewCannotShowCopyWithImpl;
@override @useResult
$Res call({
 bool captured, bool deleting
});




}
/// @nodoc
class _$DocumentPreviewCannotShowCopyWithImpl<$Res>
    implements $DocumentPreviewCannotShowCopyWith<$Res> {
  _$DocumentPreviewCannotShowCopyWithImpl(this._self, this._then);

  final DocumentPreviewCannotShow _self;
  final $Res Function(DocumentPreviewCannotShow) _then;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? captured = null,Object? deleting = null,}) {
  return _then(DocumentPreviewCannotShow(
captured: null == captured ? _self.captured : captured // ignore: cast_nullable_to_non_nullable
as bool,deleting: null == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class DocumentPreviewFailure extends DocumentPreviewState {
  const DocumentPreviewFailure({required this.retryable, this.captured = false, this.deleting = false}): super._();
  

 final  bool retryable;
@override@JsonKey() final  bool captured;
@override@JsonKey() final  bool deleting;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreviewFailureCopyWith<DocumentPreviewFailure> get copyWith => _$DocumentPreviewFailureCopyWithImpl<DocumentPreviewFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreviewFailure&&(identical(other.retryable, retryable) || other.retryable == retryable)&&(identical(other.captured, captured) || other.captured == captured)&&(identical(other.deleting, deleting) || other.deleting == deleting));
}


@override
int get hashCode => Object.hash(runtimeType,retryable,captured,deleting);



}

/// @nodoc
abstract mixin class $DocumentPreviewFailureCopyWith<$Res> implements $DocumentPreviewStateCopyWith<$Res> {
  factory $DocumentPreviewFailureCopyWith(DocumentPreviewFailure value, $Res Function(DocumentPreviewFailure) _then) = _$DocumentPreviewFailureCopyWithImpl;
@override @useResult
$Res call({
 bool retryable, bool captured, bool deleting
});




}
/// @nodoc
class _$DocumentPreviewFailureCopyWithImpl<$Res>
    implements $DocumentPreviewFailureCopyWith<$Res> {
  _$DocumentPreviewFailureCopyWithImpl(this._self, this._then);

  final DocumentPreviewFailure _self;
  final $Res Function(DocumentPreviewFailure) _then;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? retryable = null,Object? captured = null,Object? deleting = null,}) {
  return _then(DocumentPreviewFailure(
retryable: null == retryable ? _self.retryable : retryable // ignore: cast_nullable_to_non_nullable
as bool,captured: null == captured ? _self.captured : captured // ignore: cast_nullable_to_non_nullable
as bool,deleting: null == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class DocumentPreviewOffline extends DocumentPreviewState {
  const DocumentPreviewOffline({this.captured = false, this.deleting = false}): super._();
  

@override@JsonKey() final  bool captured;
@override@JsonKey() final  bool deleting;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreviewOfflineCopyWith<DocumentPreviewOffline> get copyWith => _$DocumentPreviewOfflineCopyWithImpl<DocumentPreviewOffline>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreviewOffline&&(identical(other.captured, captured) || other.captured == captured)&&(identical(other.deleting, deleting) || other.deleting == deleting));
}


@override
int get hashCode => Object.hash(runtimeType,captured,deleting);



}

/// @nodoc
abstract mixin class $DocumentPreviewOfflineCopyWith<$Res> implements $DocumentPreviewStateCopyWith<$Res> {
  factory $DocumentPreviewOfflineCopyWith(DocumentPreviewOffline value, $Res Function(DocumentPreviewOffline) _then) = _$DocumentPreviewOfflineCopyWithImpl;
@override @useResult
$Res call({
 bool captured, bool deleting
});




}
/// @nodoc
class _$DocumentPreviewOfflineCopyWithImpl<$Res>
    implements $DocumentPreviewOfflineCopyWith<$Res> {
  _$DocumentPreviewOfflineCopyWithImpl(this._self, this._then);

  final DocumentPreviewOffline _self;
  final $Res Function(DocumentPreviewOffline) _then;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? captured = null,Object? deleting = null,}) {
  return _then(DocumentPreviewOffline(
captured: null == captured ? _self.captured : captured // ignore: cast_nullable_to_non_nullable
as bool,deleting: null == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class DocumentPreviewNotFound extends DocumentPreviewState {
  const DocumentPreviewNotFound({this.captured = false, this.deleting = false}): super._();
  

@override@JsonKey() final  bool captured;
@override@JsonKey() final  bool deleting;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentPreviewNotFoundCopyWith<DocumentPreviewNotFound> get copyWith => _$DocumentPreviewNotFoundCopyWithImpl<DocumentPreviewNotFound>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentPreviewNotFound&&(identical(other.captured, captured) || other.captured == captured)&&(identical(other.deleting, deleting) || other.deleting == deleting));
}


@override
int get hashCode => Object.hash(runtimeType,captured,deleting);



}

/// @nodoc
abstract mixin class $DocumentPreviewNotFoundCopyWith<$Res> implements $DocumentPreviewStateCopyWith<$Res> {
  factory $DocumentPreviewNotFoundCopyWith(DocumentPreviewNotFound value, $Res Function(DocumentPreviewNotFound) _then) = _$DocumentPreviewNotFoundCopyWithImpl;
@override @useResult
$Res call({
 bool captured, bool deleting
});




}
/// @nodoc
class _$DocumentPreviewNotFoundCopyWithImpl<$Res>
    implements $DocumentPreviewNotFoundCopyWith<$Res> {
  _$DocumentPreviewNotFoundCopyWithImpl(this._self, this._then);

  final DocumentPreviewNotFound _self;
  final $Res Function(DocumentPreviewNotFound) _then;

/// Create a copy of DocumentPreviewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? captured = null,Object? deleting = null,}) {
  return _then(DocumentPreviewNotFound(
captured: null == captured ? _self.captured : captured // ignore: cast_nullable_to_non_nullable
as bool,deleting: null == deleting ? _self.deleting : deleting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
