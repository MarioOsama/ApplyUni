// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'password_recovery_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PasswordRecoveryEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordRecoveryEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $PasswordRecoveryEventCopyWith<$Res>  {
$PasswordRecoveryEventCopyWith(PasswordRecoveryEvent _, $Res Function(PasswordRecoveryEvent) __);
}


/// Adds pattern-matching-related methods to [PasswordRecoveryEvent].
extension PasswordRecoveryEventPatterns on PasswordRecoveryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( EmailChanged value)?  emailChanged,TResult Function( FieldLeft value)?  fieldLeft,TResult Function( EmailSubmitted value)?  emailSubmitted,TResult Function( CodeChanged value)?  codeChanged,TResult Function( CodeSubmitted value)?  codeSubmitted,TResult Function( ResendRequested value)?  resendRequested,TResult Function( NewPasswordChanged value)?  newPasswordChanged,TResult Function( ConfirmationChanged value)?  confirmationChanged,TResult Function( NewPasswordSubmitted value)?  newPasswordSubmitted,TResult Function( BackRequested value)?  backRequested,TResult Function( ContinueRequested value)?  continueRequested,TResult Function( FlowExited value)?  flowExited,TResult Function( Ticked value)?  ticked,required TResult orElse(),}){
final _that = this;
switch (_that) {
case EmailChanged() when emailChanged != null:
return emailChanged(_that);case FieldLeft() when fieldLeft != null:
return fieldLeft(_that);case EmailSubmitted() when emailSubmitted != null:
return emailSubmitted(_that);case CodeChanged() when codeChanged != null:
return codeChanged(_that);case CodeSubmitted() when codeSubmitted != null:
return codeSubmitted(_that);case ResendRequested() when resendRequested != null:
return resendRequested(_that);case NewPasswordChanged() when newPasswordChanged != null:
return newPasswordChanged(_that);case ConfirmationChanged() when confirmationChanged != null:
return confirmationChanged(_that);case NewPasswordSubmitted() when newPasswordSubmitted != null:
return newPasswordSubmitted(_that);case BackRequested() when backRequested != null:
return backRequested(_that);case ContinueRequested() when continueRequested != null:
return continueRequested(_that);case FlowExited() when flowExited != null:
return flowExited(_that);case Ticked() when ticked != null:
return ticked(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( EmailChanged value)  emailChanged,required TResult Function( FieldLeft value)  fieldLeft,required TResult Function( EmailSubmitted value)  emailSubmitted,required TResult Function( CodeChanged value)  codeChanged,required TResult Function( CodeSubmitted value)  codeSubmitted,required TResult Function( ResendRequested value)  resendRequested,required TResult Function( NewPasswordChanged value)  newPasswordChanged,required TResult Function( ConfirmationChanged value)  confirmationChanged,required TResult Function( NewPasswordSubmitted value)  newPasswordSubmitted,required TResult Function( BackRequested value)  backRequested,required TResult Function( ContinueRequested value)  continueRequested,required TResult Function( FlowExited value)  flowExited,required TResult Function( Ticked value)  ticked,}){
final _that = this;
switch (_that) {
case EmailChanged():
return emailChanged(_that);case FieldLeft():
return fieldLeft(_that);case EmailSubmitted():
return emailSubmitted(_that);case CodeChanged():
return codeChanged(_that);case CodeSubmitted():
return codeSubmitted(_that);case ResendRequested():
return resendRequested(_that);case NewPasswordChanged():
return newPasswordChanged(_that);case ConfirmationChanged():
return confirmationChanged(_that);case NewPasswordSubmitted():
return newPasswordSubmitted(_that);case BackRequested():
return backRequested(_that);case ContinueRequested():
return continueRequested(_that);case FlowExited():
return flowExited(_that);case Ticked():
return ticked(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( EmailChanged value)?  emailChanged,TResult? Function( FieldLeft value)?  fieldLeft,TResult? Function( EmailSubmitted value)?  emailSubmitted,TResult? Function( CodeChanged value)?  codeChanged,TResult? Function( CodeSubmitted value)?  codeSubmitted,TResult? Function( ResendRequested value)?  resendRequested,TResult? Function( NewPasswordChanged value)?  newPasswordChanged,TResult? Function( ConfirmationChanged value)?  confirmationChanged,TResult? Function( NewPasswordSubmitted value)?  newPasswordSubmitted,TResult? Function( BackRequested value)?  backRequested,TResult? Function( ContinueRequested value)?  continueRequested,TResult? Function( FlowExited value)?  flowExited,TResult? Function( Ticked value)?  ticked,}){
final _that = this;
switch (_that) {
case EmailChanged() when emailChanged != null:
return emailChanged(_that);case FieldLeft() when fieldLeft != null:
return fieldLeft(_that);case EmailSubmitted() when emailSubmitted != null:
return emailSubmitted(_that);case CodeChanged() when codeChanged != null:
return codeChanged(_that);case CodeSubmitted() when codeSubmitted != null:
return codeSubmitted(_that);case ResendRequested() when resendRequested != null:
return resendRequested(_that);case NewPasswordChanged() when newPasswordChanged != null:
return newPasswordChanged(_that);case ConfirmationChanged() when confirmationChanged != null:
return confirmationChanged(_that);case NewPasswordSubmitted() when newPasswordSubmitted != null:
return newPasswordSubmitted(_that);case BackRequested() when backRequested != null:
return backRequested(_that);case ContinueRequested() when continueRequested != null:
return continueRequested(_that);case FlowExited() when flowExited != null:
return flowExited(_that);case Ticked() when ticked != null:
return ticked(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String email)?  emailChanged,TResult Function( RecoveryField field)?  fieldLeft,TResult Function()?  emailSubmitted,TResult Function( String code)?  codeChanged,TResult Function()?  codeSubmitted,TResult Function()?  resendRequested,TResult Function( String password)?  newPasswordChanged,TResult Function( String confirmation)?  confirmationChanged,TResult Function()?  newPasswordSubmitted,TResult Function()?  backRequested,TResult Function()?  continueRequested,TResult Function()?  flowExited,TResult Function()?  ticked,required TResult orElse(),}) {final _that = this;
switch (_that) {
case EmailChanged() when emailChanged != null:
return emailChanged(_that.email);case FieldLeft() when fieldLeft != null:
return fieldLeft(_that.field);case EmailSubmitted() when emailSubmitted != null:
return emailSubmitted();case CodeChanged() when codeChanged != null:
return codeChanged(_that.code);case CodeSubmitted() when codeSubmitted != null:
return codeSubmitted();case ResendRequested() when resendRequested != null:
return resendRequested();case NewPasswordChanged() when newPasswordChanged != null:
return newPasswordChanged(_that.password);case ConfirmationChanged() when confirmationChanged != null:
return confirmationChanged(_that.confirmation);case NewPasswordSubmitted() when newPasswordSubmitted != null:
return newPasswordSubmitted();case BackRequested() when backRequested != null:
return backRequested();case ContinueRequested() when continueRequested != null:
return continueRequested();case FlowExited() when flowExited != null:
return flowExited();case Ticked() when ticked != null:
return ticked();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String email)  emailChanged,required TResult Function( RecoveryField field)  fieldLeft,required TResult Function()  emailSubmitted,required TResult Function( String code)  codeChanged,required TResult Function()  codeSubmitted,required TResult Function()  resendRequested,required TResult Function( String password)  newPasswordChanged,required TResult Function( String confirmation)  confirmationChanged,required TResult Function()  newPasswordSubmitted,required TResult Function()  backRequested,required TResult Function()  continueRequested,required TResult Function()  flowExited,required TResult Function()  ticked,}) {final _that = this;
switch (_that) {
case EmailChanged():
return emailChanged(_that.email);case FieldLeft():
return fieldLeft(_that.field);case EmailSubmitted():
return emailSubmitted();case CodeChanged():
return codeChanged(_that.code);case CodeSubmitted():
return codeSubmitted();case ResendRequested():
return resendRequested();case NewPasswordChanged():
return newPasswordChanged(_that.password);case ConfirmationChanged():
return confirmationChanged(_that.confirmation);case NewPasswordSubmitted():
return newPasswordSubmitted();case BackRequested():
return backRequested();case ContinueRequested():
return continueRequested();case FlowExited():
return flowExited();case Ticked():
return ticked();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String email)?  emailChanged,TResult? Function( RecoveryField field)?  fieldLeft,TResult? Function()?  emailSubmitted,TResult? Function( String code)?  codeChanged,TResult? Function()?  codeSubmitted,TResult? Function()?  resendRequested,TResult? Function( String password)?  newPasswordChanged,TResult? Function( String confirmation)?  confirmationChanged,TResult? Function()?  newPasswordSubmitted,TResult? Function()?  backRequested,TResult? Function()?  continueRequested,TResult? Function()?  flowExited,TResult? Function()?  ticked,}) {final _that = this;
switch (_that) {
case EmailChanged() when emailChanged != null:
return emailChanged(_that.email);case FieldLeft() when fieldLeft != null:
return fieldLeft(_that.field);case EmailSubmitted() when emailSubmitted != null:
return emailSubmitted();case CodeChanged() when codeChanged != null:
return codeChanged(_that.code);case CodeSubmitted() when codeSubmitted != null:
return codeSubmitted();case ResendRequested() when resendRequested != null:
return resendRequested();case NewPasswordChanged() when newPasswordChanged != null:
return newPasswordChanged(_that.password);case ConfirmationChanged() when confirmationChanged != null:
return confirmationChanged(_that.confirmation);case NewPasswordSubmitted() when newPasswordSubmitted != null:
return newPasswordSubmitted();case BackRequested() when backRequested != null:
return backRequested();case ContinueRequested() when continueRequested != null:
return continueRequested();case FlowExited() when flowExited != null:
return flowExited();case Ticked() when ticked != null:
return ticked();case _:
  return null;

}
}

}

/// @nodoc


class EmailChanged extends PasswordRecoveryEvent {
  const EmailChanged(this.email): super._();
  

 final  String email;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmailChangedCopyWith<EmailChanged> get copyWith => _$EmailChangedCopyWithImpl<EmailChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmailChanged&&(identical(other.email, email) || other.email == email));
}


@override
int get hashCode => Object.hash(runtimeType,email);



}

/// @nodoc
abstract mixin class $EmailChangedCopyWith<$Res> implements $PasswordRecoveryEventCopyWith<$Res> {
  factory $EmailChangedCopyWith(EmailChanged value, $Res Function(EmailChanged) _then) = _$EmailChangedCopyWithImpl;
@useResult
$Res call({
 String email
});




}
/// @nodoc
class _$EmailChangedCopyWithImpl<$Res>
    implements $EmailChangedCopyWith<$Res> {
  _$EmailChangedCopyWithImpl(this._self, this._then);

  final EmailChanged _self;
  final $Res Function(EmailChanged) _then;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,}) {
  return _then(EmailChanged(
null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class FieldLeft extends PasswordRecoveryEvent {
  const FieldLeft(this.field): super._();
  

 final  RecoveryField field;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldLeftCopyWith<FieldLeft> get copyWith => _$FieldLeftCopyWithImpl<FieldLeft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldLeft&&(identical(other.field, field) || other.field == field));
}


@override
int get hashCode => Object.hash(runtimeType,field);



}

/// @nodoc
abstract mixin class $FieldLeftCopyWith<$Res> implements $PasswordRecoveryEventCopyWith<$Res> {
  factory $FieldLeftCopyWith(FieldLeft value, $Res Function(FieldLeft) _then) = _$FieldLeftCopyWithImpl;
@useResult
$Res call({
 RecoveryField field
});




}
/// @nodoc
class _$FieldLeftCopyWithImpl<$Res>
    implements $FieldLeftCopyWith<$Res> {
  _$FieldLeftCopyWithImpl(this._self, this._then);

  final FieldLeft _self;
  final $Res Function(FieldLeft) _then;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field = null,}) {
  return _then(FieldLeft(
null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as RecoveryField,
  ));
}


}

/// @nodoc


class EmailSubmitted extends PasswordRecoveryEvent {
  const EmailSubmitted(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmailSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class CodeChanged extends PasswordRecoveryEvent {
  const CodeChanged(this.code): super._();
  

 final  String code;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeChangedCopyWith<CodeChanged> get copyWith => _$CodeChangedCopyWithImpl<CodeChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeChanged&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode => Object.hash(runtimeType,code);



}

/// @nodoc
abstract mixin class $CodeChangedCopyWith<$Res> implements $PasswordRecoveryEventCopyWith<$Res> {
  factory $CodeChangedCopyWith(CodeChanged value, $Res Function(CodeChanged) _then) = _$CodeChangedCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$CodeChangedCopyWithImpl<$Res>
    implements $CodeChangedCopyWith<$Res> {
  _$CodeChangedCopyWithImpl(this._self, this._then);

  final CodeChanged _self;
  final $Res Function(CodeChanged) _then;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(CodeChanged(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CodeSubmitted extends PasswordRecoveryEvent {
  const CodeSubmitted(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class ResendRequested extends PasswordRecoveryEvent {
  const ResendRequested(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResendRequested);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class NewPasswordChanged extends PasswordRecoveryEvent {
  const NewPasswordChanged(this.password): super._();
  

 final  String password;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewPasswordChangedCopyWith<NewPasswordChanged> get copyWith => _$NewPasswordChangedCopyWithImpl<NewPasswordChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewPasswordChanged&&(identical(other.password, password) || other.password == password));
}


@override
int get hashCode => Object.hash(runtimeType,password);



}

/// @nodoc
abstract mixin class $NewPasswordChangedCopyWith<$Res> implements $PasswordRecoveryEventCopyWith<$Res> {
  factory $NewPasswordChangedCopyWith(NewPasswordChanged value, $Res Function(NewPasswordChanged) _then) = _$NewPasswordChangedCopyWithImpl;
@useResult
$Res call({
 String password
});




}
/// @nodoc
class _$NewPasswordChangedCopyWithImpl<$Res>
    implements $NewPasswordChangedCopyWith<$Res> {
  _$NewPasswordChangedCopyWithImpl(this._self, this._then);

  final NewPasswordChanged _self;
  final $Res Function(NewPasswordChanged) _then;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? password = null,}) {
  return _then(NewPasswordChanged(
null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ConfirmationChanged extends PasswordRecoveryEvent {
  const ConfirmationChanged(this.confirmation): super._();
  

 final  String confirmation;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConfirmationChangedCopyWith<ConfirmationChanged> get copyWith => _$ConfirmationChangedCopyWithImpl<ConfirmationChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConfirmationChanged&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation));
}


@override
int get hashCode => Object.hash(runtimeType,confirmation);



}

/// @nodoc
abstract mixin class $ConfirmationChangedCopyWith<$Res> implements $PasswordRecoveryEventCopyWith<$Res> {
  factory $ConfirmationChangedCopyWith(ConfirmationChanged value, $Res Function(ConfirmationChanged) _then) = _$ConfirmationChangedCopyWithImpl;
@useResult
$Res call({
 String confirmation
});




}
/// @nodoc
class _$ConfirmationChangedCopyWithImpl<$Res>
    implements $ConfirmationChangedCopyWith<$Res> {
  _$ConfirmationChangedCopyWithImpl(this._self, this._then);

  final ConfirmationChanged _self;
  final $Res Function(ConfirmationChanged) _then;

/// Create a copy of PasswordRecoveryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? confirmation = null,}) {
  return _then(ConfirmationChanged(
null == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class NewPasswordSubmitted extends PasswordRecoveryEvent {
  const NewPasswordSubmitted(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewPasswordSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class BackRequested extends PasswordRecoveryEvent {
  const BackRequested(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackRequested);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class ContinueRequested extends PasswordRecoveryEvent {
  const ContinueRequested(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContinueRequested);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class FlowExited extends PasswordRecoveryEvent {
  const FlowExited(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlowExited);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class Ticked extends PasswordRecoveryEvent {
  const Ticked(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ticked);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
