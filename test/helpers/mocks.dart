import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/l10n/language_repository.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/l10n/resolve_initial_language_usecase.dart';
import 'package:apply_uni_app/core/l10n/set_language_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/create_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_change_password_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/request_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/change_password_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/get_notification_permission_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/app_version_reader.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/link_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/get_app_version_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_notification_settings_usecase.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Mock of [SecureStorageService] for repositories and the auth layer.
class MockSecureStorageService extends Mock implements SecureStorageService {}

/// Mock of [PreferencesService] for repositories and bootstrap.
class MockPreferencesService extends Mock implements PreferencesService {}

/// Mock of [ConnectivityService] for the API layer and connectivity cubit.
class MockConnectivityService extends Mock implements ConnectivityService {}

/// Mock of [ErrorReporter] to verify what reaches crash reporting.
class MockErrorReporter extends Mock implements ErrorReporter {}

/// Mock of the Sentry [Hub] to verify what `SentryErrorReporter` captures.
///
/// Matching `hint` with `any` needs `registerFallbackValue(Hint())`.
class MockHub extends Mock implements Hub {}

/// Mock of the `flutter_secure_storage` plugin.
class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

/// Mock of the `connectivity_plus` plugin.
class MockConnectivity extends Mock implements Connectivity {}

/// Mock of [AppLogger] to silence or verify logging.
class MockAppLogger extends Mock implements AppLogger {}

/// Mock of [LanguageRepository] for the language use cases.
class MockLanguageRepository extends Mock implements LanguageRepository {}

/// Mock of [ResolveInitialLanguageUseCase] for the locale cubit.
class MockResolveInitialLanguageUseCase extends Mock
    implements ResolveInitialLanguageUseCase {}

/// Mock of [SetLanguageUseCase] for the locale cubit.
class MockSetLanguageUseCase extends Mock implements SetLanguageUseCase {}

/// Mock of [LocaleCubit] for widgets that read or switch the app language.
///
/// Give it a state with `whenListen(cubit, stream, initialState: ...)`, which
/// stubs both `state` and `stream` for `context.watch` and `BlocBuilder`.
class MockLocaleCubit extends MockCubit<LocaleState> implements LocaleCubit {}

/// Mock of [WatchConnectivityUseCase] for the connectivity cubit.
class MockWatchConnectivityUseCase extends Mock
    implements WatchConnectivityUseCase {}

/// Mock of [AuthLocalDataSource] for the auth repositories.
class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

/// Mock of [AuthRepository] for the auth use cases.
class MockAuthRepository extends Mock implements AuthRepository {}

/// Mock of [AuthPreferencesRepository] for the auth use cases.
class MockAuthPreferencesRepository extends Mock
    implements AuthPreferencesRepository {}

/// Mock of [SignInUseCase] for the Sign in cubit.
class MockSignInUseCase extends Mock implements SignInUseCase {}

/// Mock of [GetSignInAttemptsUseCase] for the Sign in cubit.
class MockGetSignInAttemptsUseCase extends Mock
    implements GetSignInAttemptsUseCase {}

/// Mock of [CreateAccountUseCase] for the Create account cubit.
class MockCreateAccountUseCase extends Mock implements CreateAccountUseCase {}

/// Mock of [LoadCountriesUseCase] for the Create account cubit.
class MockLoadCountriesUseCase extends Mock implements LoadCountriesUseCase {}

/// Mock of [GetConnectivityStatusUseCase] for forms that refuse to submit
/// offline.
class MockGetConnectivityStatusUseCase extends Mock
    implements GetConnectivityStatusUseCase {}

/// Mock of [ConnectivityCubit] for widgets that show the connectivity state.
///
/// Give it a state with `whenListen(cubit, stream, initialState: ...)`, as
/// with [MockLocaleCubit].
///
/// Never await a real `ConnectivityCubit.close()` or a subscription
/// `cancel()` inside `testWidgets`: it hangs under the fake clock, so page
/// tests use this mock.
class MockConnectivityCubit extends MockCubit<ConnectivityState>
    implements ConnectivityCubit {}

/// Mock of [RequestResetCodeUseCase] for the reset flow's bloc.
class MockRequestResetCodeUseCase extends Mock
    implements RequestResetCodeUseCase {}

/// Mock of [ResetPasswordUseCase] for the reset flow's bloc.
class MockResetPasswordUseCase extends Mock implements ResetPasswordUseCase {}

/// Mock of [VerifyResetCodeUseCase] for the reset flow's bloc.
class MockVerifyResetCodeUseCase extends Mock
    implements VerifyResetCodeUseCase {}

/// Mock of [PasswordRecoveryBloc] for the reset flow's pages.
///
/// Give it a state with `whenListen(bloc, stream, initialState: ...)`.
class MockPasswordRecoveryBloc
    extends MockBloc<PasswordRecoveryEvent, PasswordRecoveryState>
    implements PasswordRecoveryBloc {}

/// Mock of [ChangePasswordUseCase] for Change password's cubit.
class MockChangePasswordUseCase extends Mock implements ChangePasswordUseCase {}

/// Mock of [GetChangePasswordAttemptsUseCase] for Change password's cubit.
class MockGetChangePasswordAttemptsUseCase extends Mock
    implements GetChangePasswordAttemptsUseCase {}

/// Mock of [ChangePasswordCubit] for Change password's page.
///
/// Give it a state with `whenListen(cubit, stream, initialState: ...)`.
class MockChangePasswordCubit extends MockCubit<ChangePasswordState>
    implements ChangePasswordCubit {}

/// Mock of [SocialSignInCubit] for the pages that show the Google and Apple
/// buttons. Stub its state with `whenListen`; `available` is read on build,
/// so `social_page_stub.dart` stubs it too.
class MockSocialSignInCubit extends MockCubit<SocialSignInState>
    implements SocialSignInCubit {}

/// Mock of [DeleteAccountUseCase] for Confirm it's you's cubit. Stub `call`
/// and `available`.
class MockDeleteAccountUseCase extends Mock implements DeleteAccountUseCase {}

/// Mock of [GetSignInMethodsUseCase] for the Profile and Delete account
/// cubits.
class MockGetSignInMethodsUseCase extends Mock
    implements GetSignInMethodsUseCase {}

/// Mock of [DeleteAccountCubit] for Confirm it's you's page. Give it a state
/// with `whenListen`.
class MockDeleteAccountCubit extends MockCubit<DeleteAccountState>
    implements DeleteAccountCubit {}

/// Mock of [AuthBloc] for pages that report to the session (Confirm it's you
/// sends `accountDeleted`).
class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

/// Mock of [StartConnectProviderUseCase] for Connected accounts' cubit.
class MockStartConnectProviderUseCase extends Mock
    implements StartConnectProviderUseCase {}

/// Mock of [ConnectProviderUseCase] for Connected accounts' cubit.
class MockConnectProviderUseCase extends Mock
    implements ConnectProviderUseCase {}

/// Mock of [DiscardSocialSignInUseCase] for the cubits that sign the phone
/// out of a provider when they are left.
class MockDiscardSocialSignInUseCase extends Mock
    implements DiscardSocialSignInUseCase {}

/// Mock of [GetNotificationPermissionUseCase] for the Notifications row.
class MockGetNotificationPermissionUseCase extends Mock
    implements GetNotificationPermissionUseCase {}

/// Mock of [OpenNotificationSettingsUseCase] for the Notifications row.
class MockOpenNotificationSettingsUseCase extends Mock
    implements OpenNotificationSettingsUseCase {}

/// Mock of [GetAppVersionUseCase] for About's Version row.
class MockGetAppVersionUseCase extends Mock implements GetAppVersionUseCase {}

/// Mock of [AppVersionReader].
class MockAppVersionReader extends Mock implements AppVersionReader {}

/// Mock of [LinkLauncher].
class MockLinkLauncher extends Mock implements LinkLauncher {}
