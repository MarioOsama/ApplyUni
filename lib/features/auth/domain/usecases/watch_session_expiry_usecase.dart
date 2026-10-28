import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';

/// Emits once each time the server rejects the current session.
class WatchSessionExpiryUseCase implements StreamUseCase<void, NoParams> {
  /// Creates the use case.
  const WatchSessionExpiryUseCase(this._auth);

  final AuthRepository _auth;

  @override
  Stream<void> call(NoParams params) => _auth.sessionExpired;
}
