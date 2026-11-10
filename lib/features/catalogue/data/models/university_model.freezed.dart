// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'university_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UniversityModel {

 int get id; String get name; String? get slug; String? get category; String? get country; String? get location; int? get programsCount; int? get studentsCount; num? get annualFeeFromUsd; String? get logoUrl; String? get imageUrl;
/// Create a copy of UniversityModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UniversityModelCopyWith<UniversityModel> get copyWith => _$UniversityModelCopyWithImpl<UniversityModel>(this as UniversityModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UniversityModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.category, category) || other.category == category)&&(identical(other.country, country) || other.country == country)&&(identical(other.location, location) || other.location == location)&&(identical(other.programsCount, programsCount) || other.programsCount == programsCount)&&(identical(other.studentsCount, studentsCount) || other.studentsCount == studentsCount)&&(identical(other.annualFeeFromUsd, annualFeeFromUsd) || other.annualFeeFromUsd == annualFeeFromUsd)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,category,country,location,programsCount,studentsCount,annualFeeFromUsd,logoUrl,imageUrl);

@override
String toString() {
  return 'UniversityModel(id: $id, name: $name, slug: $slug, category: $category, country: $country, location: $location, programsCount: $programsCount, studentsCount: $studentsCount, annualFeeFromUsd: $annualFeeFromUsd, logoUrl: $logoUrl, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class $UniversityModelCopyWith<$Res>  {
  factory $UniversityModelCopyWith(UniversityModel value, $Res Function(UniversityModel) _then) = _$UniversityModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? slug, String? category, String? country, String? location, int? programsCount, int? studentsCount, num? annualFeeFromUsd, String? logoUrl, String? imageUrl
});




}
/// @nodoc
class _$UniversityModelCopyWithImpl<$Res>
    implements $UniversityModelCopyWith<$Res> {
  _$UniversityModelCopyWithImpl(this._self, this._then);

  final UniversityModel _self;
  final $Res Function(UniversityModel) _then;

/// Create a copy of UniversityModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = freezed,Object? category = freezed,Object? country = freezed,Object? location = freezed,Object? programsCount = freezed,Object? studentsCount = freezed,Object? annualFeeFromUsd = freezed,Object? logoUrl = freezed,Object? imageUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,programsCount: freezed == programsCount ? _self.programsCount : programsCount // ignore: cast_nullable_to_non_nullable
as int?,studentsCount: freezed == studentsCount ? _self.studentsCount : studentsCount // ignore: cast_nullable_to_non_nullable
as int?,annualFeeFromUsd: freezed == annualFeeFromUsd ? _self.annualFeeFromUsd : annualFeeFromUsd // ignore: cast_nullable_to_non_nullable
as num?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UniversityModel].
extension UniversityModelPatterns on UniversityModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UniversityModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UniversityModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UniversityModel value)  $default,){
final _that = this;
switch (_that) {
case _UniversityModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UniversityModel value)?  $default,){
final _that = this;
switch (_that) {
case _UniversityModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? slug,  String? category,  String? country,  String? location,  int? programsCount,  int? studentsCount,  num? annualFeeFromUsd,  String? logoUrl,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UniversityModel() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.category,_that.country,_that.location,_that.programsCount,_that.studentsCount,_that.annualFeeFromUsd,_that.logoUrl,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? slug,  String? category,  String? country,  String? location,  int? programsCount,  int? studentsCount,  num? annualFeeFromUsd,  String? logoUrl,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _UniversityModel():
return $default(_that.id,_that.name,_that.slug,_that.category,_that.country,_that.location,_that.programsCount,_that.studentsCount,_that.annualFeeFromUsd,_that.logoUrl,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? slug,  String? category,  String? country,  String? location,  int? programsCount,  int? studentsCount,  num? annualFeeFromUsd,  String? logoUrl,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _UniversityModel() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.category,_that.country,_that.location,_that.programsCount,_that.studentsCount,_that.annualFeeFromUsd,_that.logoUrl,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _UniversityModel extends UniversityModel {
  const _UniversityModel({required this.id, required this.name, this.slug, this.category, this.country, this.location, this.programsCount, this.studentsCount, this.annualFeeFromUsd, this.logoUrl, this.imageUrl}): super._();
  factory _UniversityModel.fromJson(Map<String, dynamic> json) => _$UniversityModelFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? slug;
@override final  String? category;
@override final  String? country;
@override final  String? location;
@override final  int? programsCount;
@override final  int? studentsCount;
@override final  num? annualFeeFromUsd;
@override final  String? logoUrl;
@override final  String? imageUrl;

/// Create a copy of UniversityModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UniversityModelCopyWith<_UniversityModel> get copyWith => __$UniversityModelCopyWithImpl<_UniversityModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UniversityModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.category, category) || other.category == category)&&(identical(other.country, country) || other.country == country)&&(identical(other.location, location) || other.location == location)&&(identical(other.programsCount, programsCount) || other.programsCount == programsCount)&&(identical(other.studentsCount, studentsCount) || other.studentsCount == studentsCount)&&(identical(other.annualFeeFromUsd, annualFeeFromUsd) || other.annualFeeFromUsd == annualFeeFromUsd)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,category,country,location,programsCount,studentsCount,annualFeeFromUsd,logoUrl,imageUrl);

@override
String toString() {
  return 'UniversityModel(id: $id, name: $name, slug: $slug, category: $category, country: $country, location: $location, programsCount: $programsCount, studentsCount: $studentsCount, annualFeeFromUsd: $annualFeeFromUsd, logoUrl: $logoUrl, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$UniversityModelCopyWith<$Res> implements $UniversityModelCopyWith<$Res> {
  factory _$UniversityModelCopyWith(_UniversityModel value, $Res Function(_UniversityModel) _then) = __$UniversityModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? slug, String? category, String? country, String? location, int? programsCount, int? studentsCount, num? annualFeeFromUsd, String? logoUrl, String? imageUrl
});




}
/// @nodoc
class __$UniversityModelCopyWithImpl<$Res>
    implements _$UniversityModelCopyWith<$Res> {
  __$UniversityModelCopyWithImpl(this._self, this._then);

  final _UniversityModel _self;
  final $Res Function(_UniversityModel) _then;

/// Create a copy of UniversityModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = freezed,Object? category = freezed,Object? country = freezed,Object? location = freezed,Object? programsCount = freezed,Object? studentsCount = freezed,Object? annualFeeFromUsd = freezed,Object? logoUrl = freezed,Object? imageUrl = freezed,}) {
  return _then(_UniversityModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: freezed == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,programsCount: freezed == programsCount ? _self.programsCount : programsCount // ignore: cast_nullable_to_non_nullable
as int?,studentsCount: freezed == studentsCount ? _self.studentsCount : studentsCount // ignore: cast_nullable_to_non_nullable
as int?,annualFeeFromUsd: freezed == annualFeeFromUsd ? _self.annualFeeFromUsd : annualFeeFromUsd // ignore: cast_nullable_to_non_nullable
as num?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
