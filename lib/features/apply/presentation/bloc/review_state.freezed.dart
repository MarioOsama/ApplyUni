// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewState {

 Selection? get selection; ApplicationDraft? get draft; ProgrammeLabels get labels; ReviewStatus get status; SentApplication? get sent; Set<ApplyField>? get backToForm; ReviewNotice? get notice; DuplicateCheck get duplicates; CountryCatalog? get countryNames; Set<DocumentType>? get documentsMissing;
/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewStateCopyWith<ReviewState> get copyWith => _$ReviewStateCopyWithImpl<ReviewState>(this as ReviewState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewState&&(identical(other.selection, selection) || other.selection == selection)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.labels, labels) || other.labels == labels)&&(identical(other.status, status) || other.status == status)&&(identical(other.sent, sent) || other.sent == sent)&&const DeepCollectionEquality().equals(other.backToForm, backToForm)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.duplicates, duplicates) || other.duplicates == duplicates)&&(identical(other.countryNames, countryNames) || other.countryNames == countryNames)&&const DeepCollectionEquality().equals(other.documentsMissing, documentsMissing));
}


@override
int get hashCode => Object.hash(runtimeType,selection,draft,labels,status,sent,const DeepCollectionEquality().hash(backToForm),notice,duplicates,countryNames,const DeepCollectionEquality().hash(documentsMissing));



}

/// @nodoc
abstract mixin class $ReviewStateCopyWith<$Res>  {
  factory $ReviewStateCopyWith(ReviewState value, $Res Function(ReviewState) _then) = _$ReviewStateCopyWithImpl;
@useResult
$Res call({
 Selection? selection, ApplicationDraft? draft, ProgrammeLabels labels, ReviewStatus status, SentApplication? sent, Set<ApplyField>? backToForm, ReviewNotice? notice, DuplicateCheck duplicates, CountryCatalog? countryNames, Set<DocumentType>? documentsMissing
});




}
/// @nodoc
class _$ReviewStateCopyWithImpl<$Res>
    implements $ReviewStateCopyWith<$Res> {
  _$ReviewStateCopyWithImpl(this._self, this._then);

  final ReviewState _self;
  final $Res Function(ReviewState) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selection = freezed,Object? draft = freezed,Object? labels = null,Object? status = null,Object? sent = freezed,Object? backToForm = freezed,Object? notice = freezed,Object? duplicates = null,Object? countryNames = freezed,Object? documentsMissing = freezed,}) {
  return _then(_self.copyWith(
selection: freezed == selection ? _self.selection : selection // ignore: cast_nullable_to_non_nullable
as Selection?,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ApplicationDraft?,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as ProgrammeLabels,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReviewStatus,sent: freezed == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as SentApplication?,backToForm: freezed == backToForm ? _self.backToForm : backToForm // ignore: cast_nullable_to_non_nullable
as Set<ApplyField>?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as ReviewNotice?,duplicates: null == duplicates ? _self.duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as DuplicateCheck,countryNames: freezed == countryNames ? _self.countryNames : countryNames // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,documentsMissing: freezed == documentsMissing ? _self.documentsMissing : documentsMissing // ignore: cast_nullable_to_non_nullable
as Set<DocumentType>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewState].
extension ReviewStatePatterns on ReviewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewState value)  $default,){
final _that = this;
switch (_that) {
case _ReviewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewState value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Selection? selection,  ApplicationDraft? draft,  ProgrammeLabels labels,  ReviewStatus status,  SentApplication? sent,  Set<ApplyField>? backToForm,  ReviewNotice? notice,  DuplicateCheck duplicates,  CountryCatalog? countryNames,  Set<DocumentType>? documentsMissing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewState() when $default != null:
return $default(_that.selection,_that.draft,_that.labels,_that.status,_that.sent,_that.backToForm,_that.notice,_that.duplicates,_that.countryNames,_that.documentsMissing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Selection? selection,  ApplicationDraft? draft,  ProgrammeLabels labels,  ReviewStatus status,  SentApplication? sent,  Set<ApplyField>? backToForm,  ReviewNotice? notice,  DuplicateCheck duplicates,  CountryCatalog? countryNames,  Set<DocumentType>? documentsMissing)  $default,) {final _that = this;
switch (_that) {
case _ReviewState():
return $default(_that.selection,_that.draft,_that.labels,_that.status,_that.sent,_that.backToForm,_that.notice,_that.duplicates,_that.countryNames,_that.documentsMissing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Selection? selection,  ApplicationDraft? draft,  ProgrammeLabels labels,  ReviewStatus status,  SentApplication? sent,  Set<ApplyField>? backToForm,  ReviewNotice? notice,  DuplicateCheck duplicates,  CountryCatalog? countryNames,  Set<DocumentType>? documentsMissing)?  $default,) {final _that = this;
switch (_that) {
case _ReviewState() when $default != null:
return $default(_that.selection,_that.draft,_that.labels,_that.status,_that.sent,_that.backToForm,_that.notice,_that.duplicates,_that.countryNames,_that.documentsMissing);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewState extends ReviewState {
  const _ReviewState({this.selection, this.draft, this.labels = ProgrammeLabels.none, this.status = ReviewStatus.ready, this.sent, final  Set<ApplyField>? backToForm, this.notice, this.duplicates = DuplicateCheck.unchecked, this.countryNames, final  Set<DocumentType>? documentsMissing}): _backToForm = backToForm,_documentsMissing = documentsMissing,super._();
  

@override final  Selection? selection;
@override final  ApplicationDraft? draft;
@override@JsonKey() final  ProgrammeLabels labels;
@override@JsonKey() final  ReviewStatus status;
@override final  SentApplication? sent;
 final  Set<ApplyField>? _backToForm;
@override Set<ApplyField>? get backToForm {
  final value = _backToForm;
  if (value == null) return null;
  if (_backToForm is EqualUnmodifiableSetView) return _backToForm;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(value);
}

@override final  ReviewNotice? notice;
@override@JsonKey() final  DuplicateCheck duplicates;
@override final  CountryCatalog? countryNames;
 final  Set<DocumentType>? _documentsMissing;
@override Set<DocumentType>? get documentsMissing {
  final value = _documentsMissing;
  if (value == null) return null;
  if (_documentsMissing is EqualUnmodifiableSetView) return _documentsMissing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(value);
}


/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewStateCopyWith<_ReviewState> get copyWith => __$ReviewStateCopyWithImpl<_ReviewState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewState&&(identical(other.selection, selection) || other.selection == selection)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.labels, labels) || other.labels == labels)&&(identical(other.status, status) || other.status == status)&&(identical(other.sent, sent) || other.sent == sent)&&const DeepCollectionEquality().equals(other._backToForm, _backToForm)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.duplicates, duplicates) || other.duplicates == duplicates)&&(identical(other.countryNames, countryNames) || other.countryNames == countryNames)&&const DeepCollectionEquality().equals(other._documentsMissing, _documentsMissing));
}


@override
int get hashCode => Object.hash(runtimeType,selection,draft,labels,status,sent,const DeepCollectionEquality().hash(_backToForm),notice,duplicates,countryNames,const DeepCollectionEquality().hash(_documentsMissing));



}

/// @nodoc
abstract mixin class _$ReviewStateCopyWith<$Res> implements $ReviewStateCopyWith<$Res> {
  factory _$ReviewStateCopyWith(_ReviewState value, $Res Function(_ReviewState) _then) = __$ReviewStateCopyWithImpl;
@override @useResult
$Res call({
 Selection? selection, ApplicationDraft? draft, ProgrammeLabels labels, ReviewStatus status, SentApplication? sent, Set<ApplyField>? backToForm, ReviewNotice? notice, DuplicateCheck duplicates, CountryCatalog? countryNames, Set<DocumentType>? documentsMissing
});




}
/// @nodoc
class __$ReviewStateCopyWithImpl<$Res>
    implements _$ReviewStateCopyWith<$Res> {
  __$ReviewStateCopyWithImpl(this._self, this._then);

  final _ReviewState _self;
  final $Res Function(_ReviewState) _then;

/// Create a copy of ReviewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selection = freezed,Object? draft = freezed,Object? labels = null,Object? status = null,Object? sent = freezed,Object? backToForm = freezed,Object? notice = freezed,Object? duplicates = null,Object? countryNames = freezed,Object? documentsMissing = freezed,}) {
  return _then(_ReviewState(
selection: freezed == selection ? _self.selection : selection // ignore: cast_nullable_to_non_nullable
as Selection?,draft: freezed == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ApplicationDraft?,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as ProgrammeLabels,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReviewStatus,sent: freezed == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as SentApplication?,backToForm: freezed == backToForm ? _self._backToForm : backToForm // ignore: cast_nullable_to_non_nullable
as Set<ApplyField>?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as ReviewNotice?,duplicates: null == duplicates ? _self.duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as DuplicateCheck,countryNames: freezed == countryNames ? _self.countryNames : countryNames // ignore: cast_nullable_to_non_nullable
as CountryCatalog?,documentsMissing: freezed == documentsMissing ? _self._documentsMissing : documentsMissing // ignore: cast_nullable_to_non_nullable
as Set<DocumentType>?,
  ));
}


}

// dart format on
