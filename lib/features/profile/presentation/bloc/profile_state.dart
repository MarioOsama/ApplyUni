import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_state.freezed.dart';

/// What the Profile tab and Profile details show (spec 009, FR-032,
/// FR-033).
///
/// The details are kept on the phone, so there is no error state and no
/// skeleton: `loading` lasts a few milliseconds and shows nothing.
///
/// Names and emails are personal data: [Student]'s own `toString` hides
/// them, so this state's printed form carries none (FR-062).
@freezed
sealed class ProfileState with _$ProfileState {
  /// The details are being read from the phone.
  const factory ProfileState.loading() = ProfileLoading;

  /// The signed-in student and how they can sign in.
  ///
  /// [offline] only changes the banner (PR.7): everything shown is already
  /// on the phone.
  const factory ProfileState.ready({
    required Student student,
    required SignInMethods methods,
    @Default(false) bool offline,
  }) = ProfileReady;

  /// There is no session (the guard is already leaving the screen).
  const factory ProfileState.noSession() = ProfileNoSession;
}
