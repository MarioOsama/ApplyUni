// Core's TimeoutException is the one this file catches.
import 'dart:async' hide TimeoutException;

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/datasources/jwt_claims.dart';
import 'package:apply_uni_app/features/auth/data/datasources/student_marker.dart';
import 'package:apply_uni_app/features/auth/data/models/change_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/forgot_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/remove_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/reset_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/verify_otp_request_model.dart';
import 'package:apply_uni_app/features/auth/data/repositories/recovery_reply_mapping.dart';
import 'package:apply_uni_app/features/auth/data/repositories/session_writer.dart';
import 'package:apply_uni_app/features/auth/data/repositories/sign_in_push_address.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/known_sign_in_methods_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
// Only to tell a reply timeout from a connect or send one (research R4).
import 'package:dio/dio.dart' show DioExceptionType;
import 'package:fpdart/fpdart.dart';

part 'auth_repository_delete.dart';
part 'auth_repository_recovery.dart';

/// The [AuthRepository] over the auth API and the device's stores.
///
/// Server replies map to outcomes as research R2 and R3 describe:
///
/// - a sign-in 400 that isn't a field error is a wrong email or password.
///   Its message is not compared: the server sends the same one for both;
/// - a 429 is too many attempts;
/// - a create 400 that says the email or user already exists is a taken
///   email;
/// - a create 400 about the password ("Passwords must have at least one
///   digit …", one reply per rule) is a validation failure on `Password`,
///   so the form marks that field. The app checks the same rules first, so
///   this only shows if the server's rules change;
/// - any other create 400 is a server failure.
///
/// Password recovery and change password (spec 004) live in
/// `auth_repository_recovery.dart`, and account deletion (spec 009) in
/// `auth_repository_delete.dart`.
///
/// Nothing here throws, and only exception types are logged (FR-037).
class AuthRepositoryImpl implements AuthRepository {
  /// Creates the repository.
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    required SessionExpiredNotifier sessionExpiredNotifier,
    required AppLogger logger,
    required DateTime Function() now,
    UserDataCleaner? userDataCleaner,
    PushAddressSource? pushAddressSource,
    SocialAuthService? socialAuthService,
    KnownSignInMethodsRepository? knownMethods,
  }) : _remote = remote,
       _local = local,
       _sessionExpiredNotifier = sessionExpiredNotifier,
       _logger = logger,
       _now = now,
       _userDataCleaner = userDataCleaner,
       _pushAddressSource = pushAddressSource,
       _socialAuthService = socialAuthService,
       _knownMethods = knownMethods;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final SessionExpiredNotifier _sessionExpiredNotifier;
  final AppLogger _logger;
  final DateTime Function() _now;

  /// Drops the per-student data other features keep (spec 006, research
  /// R5). Null where no feature keeps any, as in auth's own tests.
  final UserDataCleaner? _userDataCleaner;

  /// Where a sign-in gets the phone's push address (spec 008). Null where
  /// there is no push, as in most of auth's own tests: the sign-in then goes
  /// without one.
  final PushAddressSource? _pushAddressSource;

  /// Signs the phone out of Firebase and Google at sign-out (spec 009, R18).
  /// Null where there is no provider sign-in, as in most of auth's tests.
  final SocialAuthService? _socialAuthService;

  /// The phone's record of each account's sign-in methods, which a password
  /// reset forgets (spec 009, R4). Null where there is none, as in most of
  /// auth's tests.
  final KnownSignInMethodsRepository? _knownMethods;

  // The pieces a password sign-in shares with a provider one. Built on use,
  // which keeps this constructor const.
  SessionWriter get _sessionWriter => SessionWriter(
    local: _local,
    sessionExpiredNotifier: _sessionExpiredNotifier,
    logger: _logger,
  );

  SignInPushAddress get _pushAddress =>
      SignInPushAddress(source: _pushAddressSource, logger: _logger);

  @override
  Future<Either<Failure, SignInOutcome>> signIn(SignInParams params) async {
    try {
      return Right(SignedIn(await _signInAndSave(params)));
    } on ServerException catch (e) {
      return switch (e.statusCode) {
        400 => const Right(InvalidCredentials()),
        429 => const Right(TooManyAttempts()),
        _ => Left(mapExceptionToFailure(e)),
      };
    } on Object catch (e) {
      return Left(_failureOf(e, 'Sign-in failed'));
    }
  }

  @override
  Future<Either<Failure, CreateAccountOutcome>> createAccount(
    CreateAccountParams params,
  ) async {
    try {
      await _remote.create(CreateAccountRequestModel.fromParams(params));
    } on ServerException catch (e) {
      if (e.statusCode == 400 && _saysEmailTaken(e.message)) {
        return const Right(EmailAlreadyUsed());
      }
      if (e.statusCode == 400 && _isAboutPassword(e.message)) {
        return Left(
          Failure.validation(
            fieldErrors: {
              _passwordKey: [?e.message],
            },
          ),
        );
      }
      return Left(mapExceptionToFailure(e));
    } on Object catch (e) {
      return Left(_failureOf(e, 'Create account failed'));
    }

    // The account exists now. Its reply has no session, so sign in to it
    // (research R3); if that fails for any reason, the student signs in by
    // hand with the email filled in.
    try {
      final session = await _signInAndSave(
        SignInParams(email: params.email, password: params.password),
      );
      return Right(AccountCreated(session));
    } on Object catch (e) {
      _logger.warning('Sign-in after create failed: ${e.runtimeType}');
      return Right(CreatedButSignInFailed(params.email));
    }
  }

  @override
  Future<Either<Failure, RequestCodeOutcome>> requestResetCode(
    RequestCodeParams params,
  ) => _requestResetCode(params);

  @override
  Future<Either<Failure, VerifyCodeOutcome>> verifyResetCode(
    VerifyCodeParams params,
  ) => _verifyResetCode(params);

  @override
  Future<Either<Failure, ResetPasswordOutcome>> resetPassword(
    ResetPasswordParams params,
  ) => _resetPassword(params);

  @override
  Future<Either<Failure, ChangePasswordOutcome>> changePassword(
    ChangePasswordParams params,
  ) => _changePassword(params);

  @override
  Future<Either<Failure, DeleteAccountOutcome>> deleteAccount(
    DeleteAccountProof proof,
  ) => _deleteAccount(proof);

  @override
  Future<Student?> currentStudent() async =>
      (await _local.readSession())?.student;

  /// Ends the session on the device, then tells the server without
  /// waiting for it (research R5, FR-024).
  ///
  /// Everything is cleared first, the expired-student marker too, so the
  /// device is signed out whatever the server or the connection does. The
  /// logout carries the old token explicitly, and since storage no longer
  /// holds it, a 401 can't read as an expiry. Its reply is ignored: today
  /// it is always a 302, which never ends the token on the server. Returns
  /// before the request ends and never throws; failures are logged by type.
  ///
  /// Other features' per-student data (spec 006's selection, form draft and
  /// Saved list) is dropped right after the device is cleared.
  ///
  /// The push address is read before any of that (spec 008, R7) and sent as
  /// the logout's body, so the server can stop pushing to this phone.
  @override
  Future<void> signOut() async {
    String? token;
    try {
      token = (await _local.readSession())?.token;
    } on Object catch (e) {
      _logger.warning(
        'Reading the session to sign out failed: ${e.runtimeType}',
      );
    }
    // Before anything is cleared: the cleaner below starts cancelling the
    // address, which empties the one held in memory (spec 008, R7).
    final address = _currentPushAddress();
    try {
      await _local.clearEverything();
    } on Object catch (e) {
      // Every key is still attempted (SecureStorageService.clearAll).
      _logger.warning(
        'Clearing the session on sign-out failed: ${e.runtimeType}',
      );
    }
    // Never throws (UserDataCleaner). The notifications scope inside it
    // clears the tray and the list and starts the cancel without waiting for
    // the network (spec 008 T041).
    await _userDataCleaner?.signedOut();
    // Spec 009, R18: after the device is cleared and before the logout, and
    // whether or not a token was stored. The known sign-in methods stay.
    _signOutOfProviders();
    if (token == null || token.isEmpty) return;
    unawaited(
      _remote.logout(token, address).catchError((Object e) {
        _logger.warning('The logout request failed: ${e.runtimeType}');
      }),
    );
  }

  /// Signs out of Firebase and Google without waiting (spec 009, R18). The
  /// service never throws; a failure is logged by type only, since a
  /// provider's message can hold the student's email.
  void _signOutOfProviders() {
    final service = _socialAuthService;
    if (service == null) return;
    try {
      unawaited(
        service.signOut().catchError((Object e) {
          _logger.warning('Provider sign-out failed: ${e.runtimeType}');
        }),
      );
    } on Object catch (e) {
      _logger.warning('Provider sign-out failed: ${e.runtimeType}');
    }
  }

  /// The push address held in memory, or null; never throws.
  String? _currentPushAddress() {
    try {
      final address = _pushAddressSource?.currentAddress();
      return address == null || address.isEmpty ? null : address;
    } on Object catch (e) {
      _logger.warning('Reading the push address failed: ${e.runtimeType}');
      return null;
    }
  }

  /// The launch table of data-model §6. A session with no expiry, in its
  /// details or its token, counts as valid (FR-021). A failed write clears
  /// the session and starts signed out; nothing here throws.
  ///
  /// The first launch of an install wipes the secure store first: iOS keeps
  /// the keychain after an uninstall, and a new install must not sign the
  /// previous student back in (Maro, 2026-10-27).
  @override
  Future<LaunchState> restoreSession() async {
    var found = false;
    try {
      if (!await _local.isFirstLaunchDone()) await _local.clearEverything();
      final session = await _local.readSession();
      if (session == null) {
        final launch = await _signedOutLaunch();
        // A token that can't be read reads as none, and the user id and
        // details may still be stored next to it (US3 #4).
        await _clearQuietly();
        return launch;
      }
      found = true;
      final expiresAt = session.expiresAt ?? readExpiry(session.token);
      if (expiresAt != null && !expiresAt.isAfter(_now())) {
        await _local.clearSession();
        // Without a user id there is nothing to compare the next sign-in
        // with, so no marker.
        if (session.userId.isNotEmpty) {
          await _local.writeExpiredMarker(studentMarker(session.userId));
        }
        return const ExpiredAtLaunch();
      }
      return SignedInAtLaunch(session);
    } on Object catch (e) {
      _logger.warning('Restoring the session failed: ${e.runtimeType}');
      await _clearQuietly();
      // A stored session means Welcome was seen before it.
      return SignedOutAtLaunch(onboardingSeen: found);
    }
  }

  /// Writes the marker of the student whose session it was, then clears
  /// the session (research R7). The marker goes first, so a failed clear
  /// still leaves it. Then other features drop what an expiry ends (spec
  /// 006: the Saved list; the selection is kept). Never throws: a failed
  /// write is logged by type.
  @override
  Future<void> expireSession() async {
    final userId = (await _local.readSession())?.userId ?? '';
    if (userId.isNotEmpty) {
      try {
        await _local.writeExpiredMarker(studentMarker(userId));
      } on Object catch (e) {
        _logger.warning('Writing the expiry marker failed: ${e.runtimeType}');
      }
    }
    await _clearQuietly();
    await _userDataCleaner?.sessionExpired();
  }

  @override
  Stream<void> get sessionExpired => _sessionExpiredNotifier.stream;

  /// True with no marker, or one that matches [session]'s student. The
  /// marker is used once: it is deleted either way.
  @override
  Future<bool> isReturningStudent(Session session) async {
    final marker = await _local.readExpiredMarker();
    if (marker == null) return true;
    try {
      await _local.deleteExpiredMarker();
    } on Object catch (e) {
      _logger.warning('Deleting the expiry marker failed: ${e.runtimeType}');
    }
    return marker == studentMarker(session.userId);
  }

  /// Signs in, saves the session and re-arms the expiry latch, so the next
  /// expiry is heard. Throws the data layer's exceptions.
  ///
  /// The login carries the push address when one is ready within
  /// [SignInPushAddress.wait] (spec 008 R7); the sign-in after an account is
  /// created comes through here too. Once the server has answered 200 the
  /// address is marked as in use, before the session is saved: the server
  /// holds it whatever happens to the local save. A rejected login marks
  /// nothing.
  Future<Session> _signInAndSave(SignInParams params) async {
    final address = await _pushAddress.forSignIn();
    final reply = await _remote.login(
      LoginRequestModel.fromParams(params, deviceToken: address),
    );
    if (address != null) await _pushAddress.markInUse();
    final session = reply.toEntity();
    await _sessionWriter.save(session);
    return session;
  }

  /// The launch with no session: guest mode if it was left on, else signed
  /// out. An expired-student marker means Welcome was seen.
  Future<LaunchState> _signedOutLaunch() async {
    if (await _local.isGuestMode()) return const GuestAtLaunch();
    final returning = await _local.readExpiredMarker() != null;
    return SignedOutAtLaunch(
      onboardingSeen: returning || await _local.isOnboardingSeen(),
    );
  }

  Future<void> _clearQuietly() => _sessionWriter.clearQuietly();

  /// Whether a create 400's [message] says the email is taken. The only
  /// captured one is "User with this email already exists."; the check
  /// allows small wording changes (research R2).
  static bool _saysEmailTaken(String? message) {
    final text = message?.toLowerCase() ?? '';
    return text.contains('already exists') &&
        (text.contains('email') || text.contains('user'));
  }

  /// The `fieldErrors` key of a password the server rejected, the one its
  /// validation replies use (`create_validation_400.json`).
  static const String _passwordKey = 'Password';

  /// Whether a create 400's [message] is about the password, as the four
  /// captured ones are ("Passwords must have at least one …").
  static bool _isAboutPassword(String? message) =>
      message?.toLowerCase().contains('password') ?? false;

  /// The failure for anything a call threw, logged by type only.
  Failure _failureOf(Object e, String what) {
    _logger.warning('$what: ${e.runtimeType}');
    return switch (e) {
      // A cancel can't happen here (nothing passes a cancel token), so it is
      // treated as unknown rather than crash the mapper.
      RequestCancelledException() => const Failure.unknown(),
      AppException() => mapExceptionToFailure(e),
      _ => const Failure.unknown(),
    };
  }
}
