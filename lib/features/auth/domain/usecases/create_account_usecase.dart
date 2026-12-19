import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Creates a student account and signs in to it (research R3).
///
/// A new account that is signed in leaves guest mode (FR-039).
class CreateAccountUseCase
    implements UseCase<CreateAccountOutcome, CreateAccountParams> {
  /// Creates the use case.
  const CreateAccountUseCase(this._auth, this._preferences);

  final AuthRepository _auth;
  final AuthPreferencesRepository _preferences;

  @override
  Future<Either<Failure, CreateAccountOutcome>> call(
    CreateAccountParams params,
  ) async {
    final result = await _auth.createAccount(params);
    if (result case Right(value: AccountCreated())) {
      await _preferences.leaveGuestMode();
    }
    return result;
  }
}
