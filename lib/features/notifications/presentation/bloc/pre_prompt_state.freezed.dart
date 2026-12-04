// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pre_prompt_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrePromptState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrePromptState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PrePromptState()';
}


}

/// @nodoc
class $PrePromptStateCopyWith<$Res>  {
$PrePromptStateCopyWith(PrePromptState _, $Res Function(PrePromptState) __);
}


/// Adds pattern-matching-related methods to [PrePromptState].
extension PrePromptStatePatterns on PrePromptState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PrePromptIdle value)?  idle,TResult Function( PrePromptOpen value)?  open,TResult Function( PrePromptAsking value)?  asking,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PrePromptIdle() when idle != null:
return idle(_that);case PrePromptOpen() when open != null:
return open(_that);case PrePromptAsking() when asking != null:
return asking(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PrePromptIdle value)  idle,required TResult Function( PrePromptOpen value)  open,required TResult Function( PrePromptAsking value)  asking,}){
final _that = this;
switch (_that) {
case PrePromptIdle():
return idle(_that);case PrePromptOpen():
return open(_that);case PrePromptAsking():
return asking(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PrePromptIdle value)?  idle,TResult? Function( PrePromptOpen value)?  open,TResult? Function( PrePromptAsking value)?  asking,}){
final _that = this;
switch (_that) {
case PrePromptIdle() when idle != null:
return idle(_that);case PrePromptOpen() when open != null:
return open(_that);case PrePromptAsking() when asking != null:
return asking(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  open,TResult Function()?  asking,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PrePromptIdle() when idle != null:
return idle();case PrePromptOpen() when open != null:
return open();case PrePromptAsking() when asking != null:
return asking();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  open,required TResult Function()  asking,}) {final _that = this;
switch (_that) {
case PrePromptIdle():
return idle();case PrePromptOpen():
return open();case PrePromptAsking():
return asking();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  open,TResult? Function()?  asking,}) {final _that = this;
switch (_that) {
case PrePromptIdle() when idle != null:
return idle();case PrePromptOpen() when open != null:
return open();case PrePromptAsking() when asking != null:
return asking();case _:
  return null;

}
}

}

/// @nodoc


class PrePromptIdle implements PrePromptState {
  const PrePromptIdle();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrePromptIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PrePromptState.idle()';
}


}




/// @nodoc


class PrePromptOpen implements PrePromptState {
  const PrePromptOpen();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrePromptOpen);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PrePromptState.open()';
}


}




/// @nodoc


class PrePromptAsking implements PrePromptState {
  const PrePromptAsking();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrePromptAsking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PrePromptState.asking()';
}


}




// dart format on
