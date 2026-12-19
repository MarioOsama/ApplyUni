import 'package:apply_uni_app/features/auth/domain/repositories/known_sign_in_methods_repository.dart';
import 'package:mocktail/mocktail.dart';

/// Mock of [KnownSignInMethodsRepository] for the repositories that write the
/// phone's record of sign-in methods.
class MockKnownSignInMethodsRepository extends Mock
    implements KnownSignInMethodsRepository {}
