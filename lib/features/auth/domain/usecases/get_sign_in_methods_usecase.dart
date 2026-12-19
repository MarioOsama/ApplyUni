import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/known_sign_in_methods_repository.dart';
import 'package:fpdart/fpdart.dart';

/// How the signed-in student can sign in: the session's `hasPassword` plus
/// the providers this phone has seen for the account (spec 009, research
/// R3 and R4). `null` without a session.
///
/// An unreadable record only drops the provider chips; the password chip
/// still shows, so this never fails.
class GetSignInMethodsUseCase implements UseCase<SignInMethods?, NoParams> {
  /// Creates the use case.
  const GetSignInMethodsUseCase(this._auth, this._known);

  final AuthRepository _auth;
  final KnownSignInMethodsRepository _known;

  @override
  Future<Either<Failure, SignInMethods?>> call(NoParams params) async {
    final student = await _auth.currentStudent();
    if (student == null) return const Right(null);
    final providers = (await _known.read(
      student.userId,
    )).getOrElse((_) => const {});
    return Right(
      SignInMethods(
        password: student.hasPassword,
        google: providers.contains(KnownProvider.google),
        apple: providers.contains(KnownProvider.apple),
      ),
    );
  }
}
