import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:fpdart/fpdart.dart';

/// The phone's record of which providers each account has used (spec 009,
/// research R4).
///
/// Kept per account across sign-outs and expiries; holds no name, email or
/// token. Nothing here throws: a write the store rejects comes back as a
/// `CacheFailure`, and a record that can't be read is empty.
abstract interface class KnownSignInMethodsRepository {
  /// Remembers that [userId] used [provider].
  Future<Either<Failure, Unit>> add(String userId, KnownProvider provider);

  /// Forgets [provider] for [userId] only (the server said it is not linked).
  Future<Either<Failure, Unit>> forget(String userId, KnownProvider provider);

  /// Forgets every provider of [userId]: after the account is deleted or its
  /// password is reset.
  Future<Either<Failure, Unit>> forgetAll(String userId);

  /// The providers remembered for [userId]; empty when none or unreadable.
  Future<Either<Failure, Set<KnownProvider>>> read(String userId);
}
