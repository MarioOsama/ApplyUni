import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connect_password_input.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'connected_accounts_state.freezed.dart';

/// Where a Connect is: nothing running, the provider's own sheet open, the
/// password sheet open (ST.5), or the request on its way.
enum ConnectStep {
  /// No Connect is running.
  idle,

  /// The provider's sheet is open, or the phone is checking the connection.
  signingIn,

  /// The provider signed in; the sheet asks for the ApplyUni password.
  password,

  /// The password is being checked by the server (the sheet is locked).
  connecting,
}

/// What the banner at the top of Connected accounts says, for the provider
/// the student last tried.
enum ConnectedAccountsNotice {
  /// The phone is offline; nothing was started (ST.8).
  offline,

  /// The provider's account belongs to another ApplyUni account (ST.7).
  linkedElsewhere,

  /// Anything else went wrong, so nothing changed.
  failed,
}

/// What the connect sheet says besides the countdown.
enum ConnectSheetError {
  /// The password is wrong: under the field (FR-041).
  wrongPassword,

  /// The phone is offline; nothing was sent.
  offline,

  /// The server failed or took too long; the sheet stays open to try again.
  failed,
}

/// Connected accounts (ST.4 to ST.8) and its password sheet (ST.5).
///
/// The provider's token is not here: the cubit keeps it in memory. Provider
/// emails and the typed password are personal data and secrets, so the
/// printed form carries neither (FR-062).
@Freezed(toStringOverride: false)
abstract class ConnectedAccountsState with _$ConnectedAccountsState {
  /// Creates a [ConnectedAccountsState]. [methods] is null until read from
  /// the phone, and stays null without a session.
  const factory ConnectedAccountsState({
    SignInMethods? methods,
    // The providers this phone offers: Google, and Apple on iPhone only.
    @Default(<SocialProvider>[]) List<SocialProvider> offered,
    // What the providers shared, kept only while this screen is open: the
    // phone never stores an email (spec 009 R4).
    @Default(<SocialProvider, String>{}) Map<SocialProvider, String> emails,
    @Default(ConnectStep.idle) ConnectStep step,
    // The provider being connected, or the last one tried.
    SocialProvider? provider,
    ConnectedAccountsNotice? notice,
    @Default(ConnectPasswordInput.pure()) ConnectPasswordInput password,
    @Default(false) bool passwordTouched,
    ConnectSheetError? sheetError,
    Duration? waitRemaining,
    // Set once, for the toast of ST.6; the page reports it shown.
    SocialProvider? justConnected,
  }) = _ConnectedAccountsState;

  const ConnectedAccountsState._();

  /// Whether the 30 s wait after five wrong passwords is running.
  bool get isWaiting => waitRemaining != null;

  /// Whether a Connect is running, on any step.
  bool get isBusy => step != ConnectStep.idle;

  /// Whether the password sheet is open.
  bool get sheetOpen =>
      step == ConnectStep.password || step == ConnectStep.connecting;

  /// Whether the account has a password to prove a connection with.
  bool get canConnect => methods?.password ?? false;

  /// The password's empty-field error, once touched.
  ConnectPasswordInputError? get passwordError =>
      passwordTouched ? password.error : null;

  @override
  String toString() =>
      'ConnectedAccountsState(step: $step, provider: ${provider?.id}, '
      'notice: $notice, sheetError: $sheetError, '
      'waitRemaining: $waitRemaining)';
}
