import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service_impl.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../auth_api_harness.dart';
import '../../auth_app_harness.dart';
import '../../auth_fixtures.dart';

/// Guest mode across launches (T061, FR-039), over the real repositories,
/// preferences and secure-storage service.
void main() {
  late AuthApiHarness api;

  setUp(() async {
    api = AuthApiHarness();
    await registerAuthApp(api);
    FlutterSecureStorage.setMockInitialValues({});
    await sl.unregister<SecureStorageService>();
    sl.registerLazySingleton<SecureStorageService>(
      () => SecureStorageServiceImpl(storage: const FlutterSecureStorage()),
    );
    // Past its first launch, so a relaunch doesn't wipe it (reinstall).
    await sl<PreferencesService>().markFirstLaunchDone();
  });

  Future<Either<Failure, LaunchState>> relaunch() =>
      sl<RestoreSessionUseCase>()(const NoParams());

  test('a guest relaunches as a guest; after signing in and out, as '
      'signed out', () async {
    await sl<ContinueAsGuestUseCase>()(const NoParams());
    expect(
      await relaunch(),
      const Right<Failure, LaunchState>(GuestAtLaunch()),
    );

    api.adapter
      ..onPath(ApiEndpoints.authLogin, authFakeResponse('login_success_200'))
      ..onPath(
        ApiEndpoints.authLogout,
        authFakeResponse('logout_with_token_302'),
      );
    final signedIn = await sl<SignInUseCase>()(
      const SignInParams(email: 'student@example.com', password: 'secret1'),
    );
    expect(signedIn.isRight(), isTrue);
    expect(
      await relaunch(),
      isA<Right<Failure, LaunchState>>().having(
        (r) => r.value,
        'launch',
        isA<SignedInAtLaunch>(),
      ),
    );

    await sl<SignOutUseCase>()(const NoParams());
    expect(
      await relaunch(),
      const Right<Failure, LaunchState>(
        SignedOutAtLaunch(onboardingSeen: false),
      ),
      reason: 'guest mode ended with the sign-in (FR-039)',
    );
  });
}
