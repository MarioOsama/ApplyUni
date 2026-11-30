// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upload_flow_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UploadFlowState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowState);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $UploadFlowStateCopyWith<$Res>  {
$UploadFlowStateCopyWith(UploadFlowState _, $Res Function(UploadFlowState) __);
}


/// Adds pattern-matching-related methods to [UploadFlowState].
extension UploadFlowStatePatterns on UploadFlowState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UploadFlowIdle value)?  idle,TResult Function( UploadFlowTypePicker value)?  typePicker,TResult Function( UploadFlowConfirmReplace value)?  confirmReplace,TResult Function( UploadFlowSourcePicker value)?  sourcePicker,TResult Function( UploadFlowPicking value)?  picking,TResult Function( UploadFlowRejected value)?  rejected,TResult Function( UploadFlowAccessDenied value)?  accessDenied,TResult Function( UploadFlowStarted value)?  started,TResult Function( UploadFlowOffline value)?  offline,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UploadFlowIdle() when idle != null:
return idle(_that);case UploadFlowTypePicker() when typePicker != null:
return typePicker(_that);case UploadFlowConfirmReplace() when confirmReplace != null:
return confirmReplace(_that);case UploadFlowSourcePicker() when sourcePicker != null:
return sourcePicker(_that);case UploadFlowPicking() when picking != null:
return picking(_that);case UploadFlowRejected() when rejected != null:
return rejected(_that);case UploadFlowAccessDenied() when accessDenied != null:
return accessDenied(_that);case UploadFlowStarted() when started != null:
return started(_that);case UploadFlowOffline() when offline != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UploadFlowIdle value)  idle,required TResult Function( UploadFlowTypePicker value)  typePicker,required TResult Function( UploadFlowConfirmReplace value)  confirmReplace,required TResult Function( UploadFlowSourcePicker value)  sourcePicker,required TResult Function( UploadFlowPicking value)  picking,required TResult Function( UploadFlowRejected value)  rejected,required TResult Function( UploadFlowAccessDenied value)  accessDenied,required TResult Function( UploadFlowStarted value)  started,required TResult Function( UploadFlowOffline value)  offline,}){
final _that = this;
switch (_that) {
case UploadFlowIdle():
return idle(_that);case UploadFlowTypePicker():
return typePicker(_that);case UploadFlowConfirmReplace():
return confirmReplace(_that);case UploadFlowSourcePicker():
return sourcePicker(_that);case UploadFlowPicking():
return picking(_that);case UploadFlowRejected():
return rejected(_that);case UploadFlowAccessDenied():
return accessDenied(_that);case UploadFlowStarted():
return started(_that);case UploadFlowOffline():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UploadFlowIdle value)?  idle,TResult? Function( UploadFlowTypePicker value)?  typePicker,TResult? Function( UploadFlowConfirmReplace value)?  confirmReplace,TResult? Function( UploadFlowSourcePicker value)?  sourcePicker,TResult? Function( UploadFlowPicking value)?  picking,TResult? Function( UploadFlowRejected value)?  rejected,TResult? Function( UploadFlowAccessDenied value)?  accessDenied,TResult? Function( UploadFlowStarted value)?  started,TResult? Function( UploadFlowOffline value)?  offline,}){
final _that = this;
switch (_that) {
case UploadFlowIdle() when idle != null:
return idle(_that);case UploadFlowTypePicker() when typePicker != null:
return typePicker(_that);case UploadFlowConfirmReplace() when confirmReplace != null:
return confirmReplace(_that);case UploadFlowSourcePicker() when sourcePicker != null:
return sourcePicker(_that);case UploadFlowPicking() when picking != null:
return picking(_that);case UploadFlowRejected() when rejected != null:
return rejected(_that);case UploadFlowAccessDenied() when accessDenied != null:
return accessDenied(_that);case UploadFlowStarted() when started != null:
return started(_that);case UploadFlowOffline() when offline != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( Set<DocumentType> disabled,  int maxAttachments)?  typePicker,TResult Function( DocumentType type,  String currentName)?  confirmReplace,TResult Function( DocumentType type,  String? currentName)?  sourcePicker,TResult Function( DocumentType type)?  picking,TResult Function( FileRejection rejection,  String name)?  rejected,TResult Function( PickSource source,  DocumentType type,  String? currentName)?  accessDenied,TResult Function( DocumentType type)?  started,TResult Function()?  offline,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UploadFlowIdle() when idle != null:
return idle();case UploadFlowTypePicker() when typePicker != null:
return typePicker(_that.disabled,_that.maxAttachments);case UploadFlowConfirmReplace() when confirmReplace != null:
return confirmReplace(_that.type,_that.currentName);case UploadFlowSourcePicker() when sourcePicker != null:
return sourcePicker(_that.type,_that.currentName);case UploadFlowPicking() when picking != null:
return picking(_that.type);case UploadFlowRejected() when rejected != null:
return rejected(_that.rejection,_that.name);case UploadFlowAccessDenied() when accessDenied != null:
return accessDenied(_that.source,_that.type,_that.currentName);case UploadFlowStarted() when started != null:
return started(_that.type);case UploadFlowOffline() when offline != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( Set<DocumentType> disabled,  int maxAttachments)  typePicker,required TResult Function( DocumentType type,  String currentName)  confirmReplace,required TResult Function( DocumentType type,  String? currentName)  sourcePicker,required TResult Function( DocumentType type)  picking,required TResult Function( FileRejection rejection,  String name)  rejected,required TResult Function( PickSource source,  DocumentType type,  String? currentName)  accessDenied,required TResult Function( DocumentType type)  started,required TResult Function()  offline,}) {final _that = this;
switch (_that) {
case UploadFlowIdle():
return idle();case UploadFlowTypePicker():
return typePicker(_that.disabled,_that.maxAttachments);case UploadFlowConfirmReplace():
return confirmReplace(_that.type,_that.currentName);case UploadFlowSourcePicker():
return sourcePicker(_that.type,_that.currentName);case UploadFlowPicking():
return picking(_that.type);case UploadFlowRejected():
return rejected(_that.rejection,_that.name);case UploadFlowAccessDenied():
return accessDenied(_that.source,_that.type,_that.currentName);case UploadFlowStarted():
return started(_that.type);case UploadFlowOffline():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( Set<DocumentType> disabled,  int maxAttachments)?  typePicker,TResult? Function( DocumentType type,  String currentName)?  confirmReplace,TResult? Function( DocumentType type,  String? currentName)?  sourcePicker,TResult? Function( DocumentType type)?  picking,TResult? Function( FileRejection rejection,  String name)?  rejected,TResult? Function( PickSource source,  DocumentType type,  String? currentName)?  accessDenied,TResult? Function( DocumentType type)?  started,TResult? Function()?  offline,}) {final _that = this;
switch (_that) {
case UploadFlowIdle() when idle != null:
return idle();case UploadFlowTypePicker() when typePicker != null:
return typePicker(_that.disabled,_that.maxAttachments);case UploadFlowConfirmReplace() when confirmReplace != null:
return confirmReplace(_that.type,_that.currentName);case UploadFlowSourcePicker() when sourcePicker != null:
return sourcePicker(_that.type,_that.currentName);case UploadFlowPicking() when picking != null:
return picking(_that.type);case UploadFlowRejected() when rejected != null:
return rejected(_that.rejection,_that.name);case UploadFlowAccessDenied() when accessDenied != null:
return accessDenied(_that.source,_that.type,_that.currentName);case UploadFlowStarted() when started != null:
return started(_that.type);case UploadFlowOffline() when offline != null:
return offline();case _:
  return null;

}
}

}

/// @nodoc


class UploadFlowIdle extends UploadFlowState {
  const UploadFlowIdle(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowIdle);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class UploadFlowTypePicker extends UploadFlowState {
  const UploadFlowTypePicker({required final  Set<DocumentType> disabled, this.maxAttachments = DocumentsStatus.defaultMaxAttachments}): _disabled = disabled,super._();
  

 final  Set<DocumentType> _disabled;
 Set<DocumentType> get disabled {
  if (_disabled is EqualUnmodifiableSetView) return _disabled;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_disabled);
}

@JsonKey() final  int maxAttachments;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadFlowTypePickerCopyWith<UploadFlowTypePicker> get copyWith => _$UploadFlowTypePickerCopyWithImpl<UploadFlowTypePicker>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowTypePicker&&const DeepCollectionEquality().equals(other._disabled, _disabled)&&(identical(other.maxAttachments, maxAttachments) || other.maxAttachments == maxAttachments));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_disabled),maxAttachments);



}

/// @nodoc
abstract mixin class $UploadFlowTypePickerCopyWith<$Res> implements $UploadFlowStateCopyWith<$Res> {
  factory $UploadFlowTypePickerCopyWith(UploadFlowTypePicker value, $Res Function(UploadFlowTypePicker) _then) = _$UploadFlowTypePickerCopyWithImpl;
@useResult
$Res call({
 Set<DocumentType> disabled, int maxAttachments
});




}
/// @nodoc
class _$UploadFlowTypePickerCopyWithImpl<$Res>
    implements $UploadFlowTypePickerCopyWith<$Res> {
  _$UploadFlowTypePickerCopyWithImpl(this._self, this._then);

  final UploadFlowTypePicker _self;
  final $Res Function(UploadFlowTypePicker) _then;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? disabled = null,Object? maxAttachments = null,}) {
  return _then(UploadFlowTypePicker(
disabled: null == disabled ? _self._disabled : disabled // ignore: cast_nullable_to_non_nullable
as Set<DocumentType>,maxAttachments: null == maxAttachments ? _self.maxAttachments : maxAttachments // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class UploadFlowConfirmReplace extends UploadFlowState {
  const UploadFlowConfirmReplace({required this.type, required this.currentName}): super._();
  

 final  DocumentType type;
 final  String currentName;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadFlowConfirmReplaceCopyWith<UploadFlowConfirmReplace> get copyWith => _$UploadFlowConfirmReplaceCopyWithImpl<UploadFlowConfirmReplace>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowConfirmReplace&&(identical(other.type, type) || other.type == type)&&(identical(other.currentName, currentName) || other.currentName == currentName));
}


@override
int get hashCode => Object.hash(runtimeType,type,currentName);



}

/// @nodoc
abstract mixin class $UploadFlowConfirmReplaceCopyWith<$Res> implements $UploadFlowStateCopyWith<$Res> {
  factory $UploadFlowConfirmReplaceCopyWith(UploadFlowConfirmReplace value, $Res Function(UploadFlowConfirmReplace) _then) = _$UploadFlowConfirmReplaceCopyWithImpl;
@useResult
$Res call({
 DocumentType type, String currentName
});




}
/// @nodoc
class _$UploadFlowConfirmReplaceCopyWithImpl<$Res>
    implements $UploadFlowConfirmReplaceCopyWith<$Res> {
  _$UploadFlowConfirmReplaceCopyWithImpl(this._self, this._then);

  final UploadFlowConfirmReplace _self;
  final $Res Function(UploadFlowConfirmReplace) _then;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,Object? currentName = null,}) {
  return _then(UploadFlowConfirmReplace(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DocumentType,currentName: null == currentName ? _self.currentName : currentName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UploadFlowSourcePicker extends UploadFlowState {
  const UploadFlowSourcePicker({required this.type, this.currentName}): super._();
  

 final  DocumentType type;
 final  String? currentName;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadFlowSourcePickerCopyWith<UploadFlowSourcePicker> get copyWith => _$UploadFlowSourcePickerCopyWithImpl<UploadFlowSourcePicker>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowSourcePicker&&(identical(other.type, type) || other.type == type)&&(identical(other.currentName, currentName) || other.currentName == currentName));
}


@override
int get hashCode => Object.hash(runtimeType,type,currentName);



}

/// @nodoc
abstract mixin class $UploadFlowSourcePickerCopyWith<$Res> implements $UploadFlowStateCopyWith<$Res> {
  factory $UploadFlowSourcePickerCopyWith(UploadFlowSourcePicker value, $Res Function(UploadFlowSourcePicker) _then) = _$UploadFlowSourcePickerCopyWithImpl;
@useResult
$Res call({
 DocumentType type, String? currentName
});




}
/// @nodoc
class _$UploadFlowSourcePickerCopyWithImpl<$Res>
    implements $UploadFlowSourcePickerCopyWith<$Res> {
  _$UploadFlowSourcePickerCopyWithImpl(this._self, this._then);

  final UploadFlowSourcePicker _self;
  final $Res Function(UploadFlowSourcePicker) _then;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,Object? currentName = freezed,}) {
  return _then(UploadFlowSourcePicker(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DocumentType,currentName: freezed == currentName ? _self.currentName : currentName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class UploadFlowPicking extends UploadFlowState {
  const UploadFlowPicking({required this.type}): super._();
  

 final  DocumentType type;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadFlowPickingCopyWith<UploadFlowPicking> get copyWith => _$UploadFlowPickingCopyWithImpl<UploadFlowPicking>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowPicking&&(identical(other.type, type) || other.type == type));
}


@override
int get hashCode => Object.hash(runtimeType,type);



}

/// @nodoc
abstract mixin class $UploadFlowPickingCopyWith<$Res> implements $UploadFlowStateCopyWith<$Res> {
  factory $UploadFlowPickingCopyWith(UploadFlowPicking value, $Res Function(UploadFlowPicking) _then) = _$UploadFlowPickingCopyWithImpl;
@useResult
$Res call({
 DocumentType type
});




}
/// @nodoc
class _$UploadFlowPickingCopyWithImpl<$Res>
    implements $UploadFlowPickingCopyWith<$Res> {
  _$UploadFlowPickingCopyWithImpl(this._self, this._then);

  final UploadFlowPicking _self;
  final $Res Function(UploadFlowPicking) _then;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,}) {
  return _then(UploadFlowPicking(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DocumentType,
  ));
}


}

/// @nodoc


class UploadFlowRejected extends UploadFlowState {
  const UploadFlowRejected({required this.rejection, required this.name}): super._();
  

 final  FileRejection rejection;
 final  String name;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadFlowRejectedCopyWith<UploadFlowRejected> get copyWith => _$UploadFlowRejectedCopyWithImpl<UploadFlowRejected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowRejected&&(identical(other.rejection, rejection) || other.rejection == rejection)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,rejection,name);



}

/// @nodoc
abstract mixin class $UploadFlowRejectedCopyWith<$Res> implements $UploadFlowStateCopyWith<$Res> {
  factory $UploadFlowRejectedCopyWith(UploadFlowRejected value, $Res Function(UploadFlowRejected) _then) = _$UploadFlowRejectedCopyWithImpl;
@useResult
$Res call({
 FileRejection rejection, String name
});




}
/// @nodoc
class _$UploadFlowRejectedCopyWithImpl<$Res>
    implements $UploadFlowRejectedCopyWith<$Res> {
  _$UploadFlowRejectedCopyWithImpl(this._self, this._then);

  final UploadFlowRejected _self;
  final $Res Function(UploadFlowRejected) _then;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? rejection = null,Object? name = null,}) {
  return _then(UploadFlowRejected(
rejection: null == rejection ? _self.rejection : rejection // ignore: cast_nullable_to_non_nullable
as FileRejection,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UploadFlowAccessDenied extends UploadFlowState {
  const UploadFlowAccessDenied({required this.source, required this.type, this.currentName}): super._();
  

 final  PickSource source;
 final  DocumentType type;
 final  String? currentName;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadFlowAccessDeniedCopyWith<UploadFlowAccessDenied> get copyWith => _$UploadFlowAccessDeniedCopyWithImpl<UploadFlowAccessDenied>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowAccessDenied&&(identical(other.source, source) || other.source == source)&&(identical(other.type, type) || other.type == type)&&(identical(other.currentName, currentName) || other.currentName == currentName));
}


@override
int get hashCode => Object.hash(runtimeType,source,type,currentName);



}

/// @nodoc
abstract mixin class $UploadFlowAccessDeniedCopyWith<$Res> implements $UploadFlowStateCopyWith<$Res> {
  factory $UploadFlowAccessDeniedCopyWith(UploadFlowAccessDenied value, $Res Function(UploadFlowAccessDenied) _then) = _$UploadFlowAccessDeniedCopyWithImpl;
@useResult
$Res call({
 PickSource source, DocumentType type, String? currentName
});




}
/// @nodoc
class _$UploadFlowAccessDeniedCopyWithImpl<$Res>
    implements $UploadFlowAccessDeniedCopyWith<$Res> {
  _$UploadFlowAccessDeniedCopyWithImpl(this._self, this._then);

  final UploadFlowAccessDenied _self;
  final $Res Function(UploadFlowAccessDenied) _then;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? source = null,Object? type = null,Object? currentName = freezed,}) {
  return _then(UploadFlowAccessDenied(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PickSource,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DocumentType,currentName: freezed == currentName ? _self.currentName : currentName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class UploadFlowStarted extends UploadFlowState {
  const UploadFlowStarted({required this.type}): super._();
  

 final  DocumentType type;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadFlowStartedCopyWith<UploadFlowStarted> get copyWith => _$UploadFlowStartedCopyWithImpl<UploadFlowStarted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowStarted&&(identical(other.type, type) || other.type == type));
}


@override
int get hashCode => Object.hash(runtimeType,type);



}

/// @nodoc
abstract mixin class $UploadFlowStartedCopyWith<$Res> implements $UploadFlowStateCopyWith<$Res> {
  factory $UploadFlowStartedCopyWith(UploadFlowStarted value, $Res Function(UploadFlowStarted) _then) = _$UploadFlowStartedCopyWithImpl;
@useResult
$Res call({
 DocumentType type
});




}
/// @nodoc
class _$UploadFlowStartedCopyWithImpl<$Res>
    implements $UploadFlowStartedCopyWith<$Res> {
  _$UploadFlowStartedCopyWithImpl(this._self, this._then);

  final UploadFlowStarted _self;
  final $Res Function(UploadFlowStarted) _then;

/// Create a copy of UploadFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,}) {
  return _then(UploadFlowStarted(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DocumentType,
  ));
}


}

/// @nodoc


class UploadFlowOffline extends UploadFlowState {
  const UploadFlowOffline(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadFlowOffline);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
