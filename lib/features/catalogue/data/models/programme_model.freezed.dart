// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'programme_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProgrammeModel {

 int get id; String get name; IdNameModel get university; IdNameModel get degree; IdNameModel get department; String? get imageUrl; String? get description; String? get duration; String? get studyMode; String? get intake; String? get feePerYear; num? get feePerYearUsd; Object? get scholarshipPercentage; String? get scholarshipFeePerYear;
/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgrammeModelCopyWith<ProgrammeModel> get copyWith => _$ProgrammeModelCopyWithImpl<ProgrammeModel>(this as ProgrammeModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgrammeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.university, university) || other.university == university)&&(identical(other.degree, degree) || other.degree == degree)&&(identical(other.department, department) || other.department == department)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.description, description) || other.description == description)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.studyMode, studyMode) || other.studyMode == studyMode)&&(identical(other.intake, intake) || other.intake == intake)&&(identical(other.feePerYear, feePerYear) || other.feePerYear == feePerYear)&&(identical(other.feePerYearUsd, feePerYearUsd) || other.feePerYearUsd == feePerYearUsd)&&const DeepCollectionEquality().equals(other.scholarshipPercentage, scholarshipPercentage)&&(identical(other.scholarshipFeePerYear, scholarshipFeePerYear) || other.scholarshipFeePerYear == scholarshipFeePerYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,university,degree,department,imageUrl,description,duration,studyMode,intake,feePerYear,feePerYearUsd,const DeepCollectionEquality().hash(scholarshipPercentage),scholarshipFeePerYear);

@override
String toString() {
  return 'ProgrammeModel(id: $id, name: $name, university: $university, degree: $degree, department: $department, imageUrl: $imageUrl, description: $description, duration: $duration, studyMode: $studyMode, intake: $intake, feePerYear: $feePerYear, feePerYearUsd: $feePerYearUsd, scholarshipPercentage: $scholarshipPercentage, scholarshipFeePerYear: $scholarshipFeePerYear)';
}


}

/// @nodoc
abstract mixin class $ProgrammeModelCopyWith<$Res>  {
  factory $ProgrammeModelCopyWith(ProgrammeModel value, $Res Function(ProgrammeModel) _then) = _$ProgrammeModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, IdNameModel university, IdNameModel degree, IdNameModel department, String? imageUrl, String? description, String? duration, String? studyMode, String? intake, String? feePerYear, num? feePerYearUsd, Object? scholarshipPercentage, String? scholarshipFeePerYear
});


$IdNameModelCopyWith<$Res> get university;$IdNameModelCopyWith<$Res> get degree;$IdNameModelCopyWith<$Res> get department;

}
/// @nodoc
class _$ProgrammeModelCopyWithImpl<$Res>
    implements $ProgrammeModelCopyWith<$Res> {
  _$ProgrammeModelCopyWithImpl(this._self, this._then);

  final ProgrammeModel _self;
  final $Res Function(ProgrammeModel) _then;

/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? university = null,Object? degree = null,Object? department = null,Object? imageUrl = freezed,Object? description = freezed,Object? duration = freezed,Object? studyMode = freezed,Object? intake = freezed,Object? feePerYear = freezed,Object? feePerYearUsd = freezed,Object? scholarshipPercentage = freezed,Object? scholarshipFeePerYear = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,university: null == university ? _self.university : university // ignore: cast_nullable_to_non_nullable
as IdNameModel,degree: null == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as IdNameModel,department: null == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as IdNameModel,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String?,studyMode: freezed == studyMode ? _self.studyMode : studyMode // ignore: cast_nullable_to_non_nullable
as String?,intake: freezed == intake ? _self.intake : intake // ignore: cast_nullable_to_non_nullable
as String?,feePerYear: freezed == feePerYear ? _self.feePerYear : feePerYear // ignore: cast_nullable_to_non_nullable
as String?,feePerYearUsd: freezed == feePerYearUsd ? _self.feePerYearUsd : feePerYearUsd // ignore: cast_nullable_to_non_nullable
as num?,scholarshipPercentage: freezed == scholarshipPercentage ? _self.scholarshipPercentage : scholarshipPercentage ,scholarshipFeePerYear: freezed == scholarshipFeePerYear ? _self.scholarshipFeePerYear : scholarshipFeePerYear // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdNameModelCopyWith<$Res> get university {
  
  return $IdNameModelCopyWith<$Res>(_self.university, (value) {
    return _then(_self.copyWith(university: value));
  });
}/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdNameModelCopyWith<$Res> get degree {
  
  return $IdNameModelCopyWith<$Res>(_self.degree, (value) {
    return _then(_self.copyWith(degree: value));
  });
}/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdNameModelCopyWith<$Res> get department {
  
  return $IdNameModelCopyWith<$Res>(_self.department, (value) {
    return _then(_self.copyWith(department: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProgrammeModel].
extension ProgrammeModelPatterns on ProgrammeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgrammeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgrammeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgrammeModel value)  $default,){
final _that = this;
switch (_that) {
case _ProgrammeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgrammeModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProgrammeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  IdNameModel university,  IdNameModel degree,  IdNameModel department,  String? imageUrl,  String? description,  String? duration,  String? studyMode,  String? intake,  String? feePerYear,  num? feePerYearUsd,  Object? scholarshipPercentage,  String? scholarshipFeePerYear)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgrammeModel() when $default != null:
return $default(_that.id,_that.name,_that.university,_that.degree,_that.department,_that.imageUrl,_that.description,_that.duration,_that.studyMode,_that.intake,_that.feePerYear,_that.feePerYearUsd,_that.scholarshipPercentage,_that.scholarshipFeePerYear);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  IdNameModel university,  IdNameModel degree,  IdNameModel department,  String? imageUrl,  String? description,  String? duration,  String? studyMode,  String? intake,  String? feePerYear,  num? feePerYearUsd,  Object? scholarshipPercentage,  String? scholarshipFeePerYear)  $default,) {final _that = this;
switch (_that) {
case _ProgrammeModel():
return $default(_that.id,_that.name,_that.university,_that.degree,_that.department,_that.imageUrl,_that.description,_that.duration,_that.studyMode,_that.intake,_that.feePerYear,_that.feePerYearUsd,_that.scholarshipPercentage,_that.scholarshipFeePerYear);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  IdNameModel university,  IdNameModel degree,  IdNameModel department,  String? imageUrl,  String? description,  String? duration,  String? studyMode,  String? intake,  String? feePerYear,  num? feePerYearUsd,  Object? scholarshipPercentage,  String? scholarshipFeePerYear)?  $default,) {final _that = this;
switch (_that) {
case _ProgrammeModel() when $default != null:
return $default(_that.id,_that.name,_that.university,_that.degree,_that.department,_that.imageUrl,_that.description,_that.duration,_that.studyMode,_that.intake,_that.feePerYear,_that.feePerYearUsd,_that.scholarshipPercentage,_that.scholarshipFeePerYear);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ProgrammeModel extends ProgrammeModel {
  const _ProgrammeModel({required this.id, required this.name, required this.university, required this.degree, required this.department, this.imageUrl, this.description, this.duration, this.studyMode, this.intake, this.feePerYear, this.feePerYearUsd, this.scholarshipPercentage, this.scholarshipFeePerYear}): super._();
  factory _ProgrammeModel.fromJson(Map<String, dynamic> json) => _$ProgrammeModelFromJson(json);

@override final  int id;
@override final  String name;
@override final  IdNameModel university;
@override final  IdNameModel degree;
@override final  IdNameModel department;
@override final  String? imageUrl;
@override final  String? description;
@override final  String? duration;
@override final  String? studyMode;
@override final  String? intake;
@override final  String? feePerYear;
@override final  num? feePerYearUsd;
@override final  Object? scholarshipPercentage;
@override final  String? scholarshipFeePerYear;

/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgrammeModelCopyWith<_ProgrammeModel> get copyWith => __$ProgrammeModelCopyWithImpl<_ProgrammeModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgrammeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.university, university) || other.university == university)&&(identical(other.degree, degree) || other.degree == degree)&&(identical(other.department, department) || other.department == department)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.description, description) || other.description == description)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.studyMode, studyMode) || other.studyMode == studyMode)&&(identical(other.intake, intake) || other.intake == intake)&&(identical(other.feePerYear, feePerYear) || other.feePerYear == feePerYear)&&(identical(other.feePerYearUsd, feePerYearUsd) || other.feePerYearUsd == feePerYearUsd)&&const DeepCollectionEquality().equals(other.scholarshipPercentage, scholarshipPercentage)&&(identical(other.scholarshipFeePerYear, scholarshipFeePerYear) || other.scholarshipFeePerYear == scholarshipFeePerYear));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,university,degree,department,imageUrl,description,duration,studyMode,intake,feePerYear,feePerYearUsd,const DeepCollectionEquality().hash(scholarshipPercentage),scholarshipFeePerYear);

@override
String toString() {
  return 'ProgrammeModel(id: $id, name: $name, university: $university, degree: $degree, department: $department, imageUrl: $imageUrl, description: $description, duration: $duration, studyMode: $studyMode, intake: $intake, feePerYear: $feePerYear, feePerYearUsd: $feePerYearUsd, scholarshipPercentage: $scholarshipPercentage, scholarshipFeePerYear: $scholarshipFeePerYear)';
}


}

/// @nodoc
abstract mixin class _$ProgrammeModelCopyWith<$Res> implements $ProgrammeModelCopyWith<$Res> {
  factory _$ProgrammeModelCopyWith(_ProgrammeModel value, $Res Function(_ProgrammeModel) _then) = __$ProgrammeModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, IdNameModel university, IdNameModel degree, IdNameModel department, String? imageUrl, String? description, String? duration, String? studyMode, String? intake, String? feePerYear, num? feePerYearUsd, Object? scholarshipPercentage, String? scholarshipFeePerYear
});


@override $IdNameModelCopyWith<$Res> get university;@override $IdNameModelCopyWith<$Res> get degree;@override $IdNameModelCopyWith<$Res> get department;

}
/// @nodoc
class __$ProgrammeModelCopyWithImpl<$Res>
    implements _$ProgrammeModelCopyWith<$Res> {
  __$ProgrammeModelCopyWithImpl(this._self, this._then);

  final _ProgrammeModel _self;
  final $Res Function(_ProgrammeModel) _then;

/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? university = null,Object? degree = null,Object? department = null,Object? imageUrl = freezed,Object? description = freezed,Object? duration = freezed,Object? studyMode = freezed,Object? intake = freezed,Object? feePerYear = freezed,Object? feePerYearUsd = freezed,Object? scholarshipPercentage = freezed,Object? scholarshipFeePerYear = freezed,}) {
  return _then(_ProgrammeModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,university: null == university ? _self.university : university // ignore: cast_nullable_to_non_nullable
as IdNameModel,degree: null == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as IdNameModel,department: null == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as IdNameModel,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String?,studyMode: freezed == studyMode ? _self.studyMode : studyMode // ignore: cast_nullable_to_non_nullable
as String?,intake: freezed == intake ? _self.intake : intake // ignore: cast_nullable_to_non_nullable
as String?,feePerYear: freezed == feePerYear ? _self.feePerYear : feePerYear // ignore: cast_nullable_to_non_nullable
as String?,feePerYearUsd: freezed == feePerYearUsd ? _self.feePerYearUsd : feePerYearUsd // ignore: cast_nullable_to_non_nullable
as num?,scholarshipPercentage: freezed == scholarshipPercentage ? _self.scholarshipPercentage : scholarshipPercentage ,scholarshipFeePerYear: freezed == scholarshipFeePerYear ? _self.scholarshipFeePerYear : scholarshipFeePerYear // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdNameModelCopyWith<$Res> get university {
  
  return $IdNameModelCopyWith<$Res>(_self.university, (value) {
    return _then(_self.copyWith(university: value));
  });
}/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdNameModelCopyWith<$Res> get degree {
  
  return $IdNameModelCopyWith<$Res>(_self.degree, (value) {
    return _then(_self.copyWith(degree: value));
  });
}/// Create a copy of ProgrammeModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IdNameModelCopyWith<$Res> get department {
  
  return $IdNameModelCopyWith<$Res>(_self.department, (value) {
    return _then(_self.copyWith(department: value));
  });
}
}

// dart format on
