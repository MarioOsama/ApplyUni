import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_link_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/repositories/session_writer.dart';
import 'package:apply_uni_app/features/auth/data/repositories/sign_in_push_address.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/known_sign_in_methods_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The [SocialAuthRepository] over the auth API and the device's stores.
///
/// Server replies map to outcomes as research R2 describes. Only two 400
/// messages are read, case-insensitively and never shown:
///
/// - "Social sign-in failed. Please try again." (captured): the token was
///   refused;
/// - "… only available for client accounts." (backend guide, not captured):
///   the account isn't a student's.
///
/// Any other 400 stays a `ServerFailure`. Nothing here throws, and only
/// exception types are logged: tokens, emails and names are personal data
/// (FR-037, research R19).
class SocialAuthRepositoryImpl implements SocialAuthRepository {
  /// Creates the repository.
  const SocialAuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required SessionWriter sessionWriter,
    required SignInPushAddress pushAddress,
    required KnownSignInMethodsRepository knownMethods,
    required AppLogger logger,
  }) : _remote = remote,
       _sessionWriter = sessionWriter,
       _pushAddress = pushAddress,
       _knownMethods = knownMethods,
       _logger = logger;

  final AuthRemoteDataSource _remote;
  final SessionWriter _sessionWriter;
  final SignInPushAddress _pushAddress;
  final KnownSignInMethodsRepository _knownMethods;
  final AppLogger _logger;

  @override
  Future<Either<Failure, SocialLoginOutcome>> socialLogin(
    SocialProvider provider,
    String idToken,
  ) async {
    try {
      final address = await _pushAddress.forSignIn();
      final reply = await _remote.socialLogin(
        SocialLoginRequestModel(idToken: idToken, deviceToken: address),
      );
      return Right(await _outcomeOf(reply, provider, sentAddress: address));
    } on ServerException catch (e) {
      final text = e.message?.toLowerCase() ?? '';
      if (e.statusCode == 400 && text.contains('only available for client')) {
        return const Right(SocialLoginStudentsOnly());
      }
      if (e.statusCode == 400 && text.contains('social sign-in failed')) {
        return const Right(SocialLoginRefused());
      }
      return Left(mapExceptionToFailure(e));
    } on Object catch (e) {
      return Left(_failureOf(e, 'Social sign-in failed'));
    }
  }

  Future<SocialLoginOutcome> _outcomeOf(
    SocialLoginResponseModel reply,
    SocialProvider provider, {
    required String? sentAddress,
  }) async {
    switch (reply.status) {
      case SocialLoginStatus.loggedIn:
        final login = reply.login;
        if (login == null) return const SocialLoginRefused();
        return SocialLoginSignedIn(
          await _saveSignIn(login, provider, sentAddress: sentAddress),
        );
      case SocialLoginStatus.registrationRequired:
        return SocialLoginNeedsAccount(
          ProviderHints(
            firstName: reply.firstName,
            lastName: reply.lastName,
            email: reply.email,
          ),
        );
      case SocialLoginStatus.linkRequired:
        final email = reply.email;
        if (email == null || email.isEmpty) {
          // Linking finds the account by this email; without it the student
          // can't go on.
          _logger.warning('A link-needed reply came without an email');
          return const SocialLoginRefused();
        }
        // The record is not touched: the reply names no account, and the
        // record is keyed by account (research R4; spec gap reported).
        return SocialLoginNeedsLink(email);
      case SocialLoginStatus.unknown:
        _logger.warning('A provider sign-in reply had an unknown status');
        return const SocialLoginRefused();
    }
  }

  /// Creates the account with `Auth/create` and the provider's token, no
  /// password (spec 009 R2, `social/create_with_token_*`).
  ///
  /// The reply is a sign-in, so a 200 saves the session as a provider
  /// sign-in does. Refusals are told apart by their message, which is read
  /// and never shown: the phone is checked before the email, since the
  /// phone's message also says "User … already exists".
  @override
  Future<Either<Failure, CompleteAccountOutcome>> completeAccount({
    required SocialProvider provider,
    required String idToken,
    required String firstName,
    required String lastName,
    required String email,
    required String phoneE164,
  }) async {
    try {
      final address = await _pushAddress.forSignIn();
      final reply = await _remote.createWithToken(
        CreateAccountRequestModel.withIdToken(
          email: email.trim().toLowerCase(),
          firstName: firstName.trim(),
          lastName: lastName.trim(),
          phoneNumber: phoneE164,
          idToken: idToken,
          deviceToken: address,
        ),
      );
      final login = reply.login;
      if (reply.status != SocialLoginStatus.loggedIn || login == null) {
        // The account may exist, but the reply isn't the sign-in the contract
        // promises: signing in again is the student's to ask for.
        _logger.warning('A create reply held no sign-in');
        return const Right(CompleteRefused());
      }
      final session = await _saveSignIn(
        login,
        provider,
        sentAddress: address,
      );
      return Right(AccountCompleted(session));
    } on ServerException catch (e) {
      final text = e.message?.toLowerCase() ?? '';
      if (e.statusCode == 400) {
        if (text.contains('phone') && text.contains('already exists')) {
          return const Right(CompletePhoneTaken());
        }
        if (text.contains('social sign-in failed')) {
          return const Right(CompleteRefused());
        }
        if (text.contains('already registered')) {
          return _signInAgain(provider, idToken);
        }
        if (text.contains('already exists') &&
            (text.contains('email') || text.contains('user'))) {
          return const Right(CompleteEmailTaken());
        }
      }
      return Left(mapExceptionToFailure(e));
    } on Object catch (e) {
      return Left(_failureOf(e, 'Complete account failed'));
    }
  }

  /// The provider account is registered already (a create whose reply was
  /// lost, say): signs in with the same token, as the student would.
  Future<Either<Failure, CompleteAccountOutcome>> _signInAgain(
    SocialProvider provider,
    String idToken,
  ) async {
    final result = await socialLogin(provider, idToken);
    return result.map(
      (outcome) => switch (outcome) {
        SocialLoginSignedIn(:final session) => AccountCompleted(session),
        // A password account has the email after all.
        SocialLoginNeedsLink() => const CompleteEmailTaken(),
        SocialLoginRefused() => const CompleteRefused(),
        // Registered, yet the server asks for an account or turns it away:
        // nothing the student can fix here.
        SocialLoginNeedsAccount() ||
        SocialLoginStudentsOnly() => const CompleteAlreadyRegistered(),
      },
    );
  }

  /// Saves the session of a sign-in the server answered with 200 and adds
  /// the provider to the account's record (spec 009 R9, R4).
  ///
  /// The push address is marked as in use first, as a password sign-in
  /// does: the server holds it whatever the local save does.
  Future<Session> _saveSignIn(
    LoginResponseModel login,
    SocialProvider provider, {
    required String? sentAddress,
  }) async {
    if (sentAddress != null) await _pushAddress.markInUse();
    final session = login.toEntity();
    await _sessionWriter.save(session);
    // A failed record write must not fail the sign-in; the record logs it.
    final known = KnownProvider.fromProviderId(provider.id);
    if (known != null) await _knownMethods.add(session.userId, known);
    return session;
  }

  /// Links [provider] to the password account of the sign-in with
  /// `Auth/social-link`, no bearer (spec 009 R2, `social/social_link_*`).
  ///
  /// A 200 `LoggedIn` signs the student in, also when the provider was linked
  /// already (G7, captured). 400 replies are told apart by their message,
  /// which is read and never shown. They are not all "wrong password", as at
  /// sign-in: the field errors of `social_link_validation_400.json` stay a
  /// `ValidationFailure`.
  ///
  /// - "Invalid Email or Password" (captured, also when [email] has no
  ///   account): [LinkWrongPassword];
  /// - "Social sign-in failed. Please try again." (captured): [LinkRefused];
  /// - "… already linked to another user" is PROVISIONAL (spec 009 R2: no
  ///   third account to capture it with): [LinkLinkedElsewhere].
  ///
  /// The "client accounts only" refusal has no outcome of its own here: the
  /// student typed the account's own email, so it falls through to a
  /// `ServerFailure`, which the screen words as a general error.
  @override
  Future<Either<Failure, LinkOutcome>> link({
    required SocialProvider provider,
    required String idToken,
    required String password,
    String? email,
  }) async {
    try {
      final address = await _pushAddress.forSignIn();
      final reply = await _remote.socialLink(
        SocialLinkRequestModel(
          idToken: idToken,
          password: password,
          email: email?.trim().toLowerCase(),
          deviceToken: address,
        ),
      );
      final login = reply.login;
      if (reply.status != SocialLoginStatus.loggedIn || login == null) {
        // The link may have happened, but the reply isn't the sign-in the
        // contract promises: signing in again is the student's to ask for.
        _logger.warning('A link reply held no sign-in');
        return const Right(LinkRefused());
      }
      return Right(
        LinkSignedIn(await _saveSignIn(login, provider, sentAddress: address)),
      );
    } on ServerException catch (e) {
      final text = e.message?.toLowerCase() ?? '';
      if (e.statusCode == 400) {
        if (text.contains('invalid email or password')) {
          return const Right(LinkWrongPassword());
        }
        if (text.contains('social sign-in failed')) {
          return const Right(LinkRefused());
        }
        if (text.contains('already linked') && text.contains('another')) {
          return const Right(LinkLinkedElsewhere());
        }
      }
      return Left(mapExceptionToFailure(e));
    } on Object catch (e) {
      return Left(_failureOf(e, 'Link failed'));
    }
  }

  // TODO(T065): connect a provider to the signed-in account.
  @override
  Future<Either<Failure, LinkOutcome>> connect({
    required SocialProvider provider,
    required String idToken,
    required String password,
  }) async => const Left(Failure.unknown());

  /// The failure for anything a call threw, logged by type only.
  Failure _failureOf(Object e, String what) {
    _logger.warning('$what: ${e.runtimeType}');
    return switch (e) {
      // Nothing passes a cancel token here, so a cancel is unknown rather
      // than a crash in the mapper.
      RequestCancelledException() => const Failure.unknown(),
      AppException() => mapExceptionToFailure(e),
      _ => const Failure.unknown(),
    };
  }
}
