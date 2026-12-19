import 'package:apply_uni_app/core/auth/firebase_social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_preferences_repository_impl.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/data/repositories/known_sign_in_methods_repository_impl.dart';
import 'package:apply_uni_app/features/auth/data/repositories/session_writer.dart';
import 'package:apply_uni_app/features/auth/data/repositories/sign_in_push_address.dart';
import 'package:apply_uni_app/features/auth/data/repositories/social_auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/known_sign_in_methods_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/complete_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/create_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_change_password_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_pending_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_attempts_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_sign_in_methods_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_signed_in_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/link_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/mark_onboarding_seen_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/request_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_social_link_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/watch_session_expiry_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/change_password_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

/// Registers the auth feature (specs 003 and 004) in [sl] (CLAUDE.md §4:
/// the app layer composes the features).
///
/// Needs the core and network services (`ApiClient`, the storage services,
/// `SessionExpiredNotifier`, `AppLogger`). Data sources, repositories and
/// use cases are lazy singletons. `AuthBloc` is a factory that takes its
/// initial state as a parameter, since bootstrap decides it at launch:
/// `sl<AuthBloc>(param1: initialState)`. `PasswordRecoveryBloc` likewise
/// takes the flow's mode and starting email.
void registerAuthDependencies(GetIt sl) {
  // The app's clock, unless something registered one before.
  if (!sl.isRegistered<DateTime Function()>()) {
    sl.registerLazySingleton<DateTime Function()>(() => DateTime.now);
  }
  // The countdowns' ticker (spec 004), unless a test registered a fake.
  if (!sl.isRegistered<Ticker>()) {
    sl.registerLazySingleton<Ticker>(PeriodicTicker.new);
  }
  // The country list's loader, unless a test registered one before.
  if (!sl.isRegistered<Future<CountryCatalog> Function()>()) {
    sl.registerLazySingleton<Future<CountryCatalog> Function()>(
      () =>
          () => CountryCatalog.load(rootBundle),
    );
  }

  // Google and Apple sign-in (spec 009), unless a test registered a fake.
  // Building the service loads no plugin: Firebase is initialised in
  // bootstrap, and the plugins are touched only when a sign-in runs.
  if (!sl.isRegistered<SocialAuthService>()) {
    sl.registerLazySingleton<SocialAuthService>(
      () => FirebaseSocialAuthService(logger: sl()),
    );
  }

  sl
    // Data.
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(sl()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSource(sl(), sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remote: sl(),
        local: sl(),
        sessionExpiredNotifier: sl(),
        logger: sl(),
        now: sl<DateTime Function()>(),
        userDataCleaner: sl(),
        // The push feature registers it (spec 008); resolved when the
        // repository is first used, so the order of the registrations
        // doesn't matter, and where it is absent a sign-in goes without an
        // address.
        pushAddressSource: sl.isRegistered<PushAddressSource>()
            ? sl<PushAddressSource>()
            : null,
        // Signs the phone out of Firebase and Google at sign-out (spec 009).
        socialAuthService: sl<SocialAuthService>(),
        // A password reset forgets the account's providers (spec 009, R4).
        knownMethods: sl<KnownSignInMethodsRepository>(),
      ),
    )
    // Google and Apple sign-in against the server (spec 009). The helpers
    // are the ones the password sign-in uses, built over the same stores.
    ..registerLazySingleton<SocialAuthRepository>(
      () => SocialAuthRepositoryImpl(
        remote: sl(),
        sessionWriter: SessionWriter(
          local: sl(),
          sessionExpiredNotifier: sl(),
          logger: sl(),
        ),
        pushAddress: SignInPushAddress(
          source: sl.isRegistered<PushAddressSource>()
              ? sl<PushAddressSource>()
              : null,
          logger: sl(),
        ),
        knownMethods: sl(),
        logger: sl(),
      ),
    )
    ..registerLazySingleton<AuthPreferencesRepository>(
      () => AuthPreferencesRepositoryImpl(
        local: sl(),
        logger: sl(),
        now: sl<DateTime Function()>(),
      ),
    )
    // Use cases.
    ..registerLazySingleton<SignInUseCase>(
      () => SignInUseCase(sl(), sl(), now: sl<DateTime Function()>()),
    )
    ..registerLazySingleton<CreateAccountUseCase>(
      () => CreateAccountUseCase(sl(), sl()),
    )
    ..registerLazySingleton<SignOutUseCase>(() => SignOutUseCase(sl(), sl()))
    ..registerLazySingleton<RestoreSessionUseCase>(
      () => RestoreSessionUseCase(sl()),
    )
    ..registerLazySingleton<WatchSessionExpiryUseCase>(
      () => WatchSessionExpiryUseCase(sl()),
    )
    ..registerLazySingleton<ExpireSessionUseCase>(
      () => ExpireSessionUseCase(sl(), sl()),
    )
    ..registerLazySingleton<CheckReturningStudentUseCase>(
      () => CheckReturningStudentUseCase(sl()),
    )
    ..registerLazySingleton<ContinueAsGuestUseCase>(
      () => ContinueAsGuestUseCase(sl()),
    )
    ..registerLazySingleton<MarkOnboardingSeenUseCase>(
      () => MarkOnboardingSeenUseCase(sl()),
    )
    ..registerLazySingleton<GetSignInAttemptsUseCase>(
      () => GetSignInAttemptsUseCase(sl()),
    )
    ..registerLazySingleton<GetSignedInStudentUseCase>(
      () => GetSignedInStudentUseCase(sl()),
    )
    // The pending Google or Apple sign-in (spec 009), memory only. A
    // singleton: the flow's routes share it. Cleared on sign-out below.
    ..registerLazySingleton<SocialSignInSession>(SocialSignInSession.new)
    // The domain's view of the same instance.
    ..registerLazySingleton<PendingSocialSignInStore>(
      () => sl<SocialSignInSession>(),
    )
    // The phone's record of each account's sign-in methods (spec 009, R4).
    // A singleton: it holds the queue that keeps its writes in order.
    ..registerLazySingleton<KnownSignInMethodsRepository>(
      () => KnownSignInMethodsRepositoryImpl(local: sl(), logger: sl()),
    )
    ..registerLazySingleton<GetSignInMethodsUseCase>(
      () => GetSignInMethodsUseCase(sl(), sl()),
    )
    ..registerLazySingleton<SocialSignInUseCase>(
      () => SocialSignInUseCase(sl(), sl(), sl(), sl()),
    )
    // Complete your account (spec 009, US2).
    ..registerLazySingleton<CompleteSocialAccountUseCase>(
      () => CompleteSocialAccountUseCase(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<GetPendingSocialSignInUseCase>(
      () => GetPendingSocialSignInUseCase(sl()),
    )
    ..registerLazySingleton<DiscardSocialSignInUseCase>(
      () => DiscardSocialSignInUseCase(sl(), sl()),
    )
    ..registerLazySingleton<StartSocialLinkUseCase>(
      () => StartSocialLinkUseCase(sl()),
    )
    // Link account (spec 009, US3). It keeps Sign in's attempt count.
    ..registerLazySingleton<LinkSocialAccountUseCase>(
      () => LinkSocialAccountUseCase(
        sl(),
        sl(),
        sl(),
        sl(),
        now: sl<DateTime Function()>(),
      ),
    )
    // Password recovery and change password (spec 004). The bloc and the
    // cubit are registered by their stories.
    ..registerLazySingleton<RequestResetCodeUseCase>(
      () => RequestResetCodeUseCase(sl()),
    )
    ..registerLazySingleton<VerifyResetCodeUseCase>(
      () => VerifyResetCodeUseCase(sl()),
    )
    ..registerLazySingleton<ResetPasswordUseCase>(
      () => ResetPasswordUseCase(sl(), sl()),
    )
    ..registerLazySingleton<ChangePasswordUseCase>(
      () => ChangePasswordUseCase(sl(), sl(), now: sl<DateTime Function()>()),
    )
    ..registerLazySingleton<GetChangePasswordAttemptsUseCase>(
      () => GetChangePasswordAttemptsUseCase(sl()),
    )
    // Delete account (spec 009, US4). Its wrong-password count is Change
    // password's, not Sign in's.
    ..registerLazySingleton<DeleteAccountUseCase>(
      () => DeleteAccountUseCase(
        sl(),
        sl(),
        sl(),
        now: sl<DateTime Function()>(),
      ),
    )
    // Connect on Connected accounts (spec 009, US9). It shares Change
    // password's attempt count, as Delete account does.
    ..registerLazySingleton<StartConnectProviderUseCase>(
      () => StartConnectProviderUseCase(sl()),
    )
    ..registerLazySingleton<ConnectProviderUseCase>(
      () => ConnectProviderUseCase(
        sl(),
        sl(),
        sl(),
        now: sl<DateTime Function()>(),
      ),
    )
    ..registerLazySingleton<LoadCountriesUseCase>(
      () => LoadCountriesUseCase(sl<Future<CountryCatalog> Function()>()),
    )
    // Blocs.
    ..registerFactoryParam<AuthBloc, AuthState, void>(
      (initial, _) => AuthBloc(
        initial: initial,
        watchSessionExpiry: sl(),
        expireSession: sl(),
        checkReturningStudent: sl(),
        signOut: sl(),
        continueAsGuest: sl(),
      ),
    )
    ..registerFactory<SignInCubit>(
      () => SignInCubit(
        signIn: sl(),
        getAttempts: sl(),
        getConnectivity: sl(),
        now: sl<DateTime Function()>(),
      ),
    )
    ..registerFactory<SocialSignInCubit>(
      () => SocialSignInCubit(signIn: sl(), getConnectivity: sl()),
    )
    ..registerFactory<CompleteAccountCubit>(
      () => CompleteAccountCubit(
        getPending: sl(),
        completeAccount: sl(),
        signIn: sl(),
        discard: sl(),
        startLink: sl(),
        getConnectivity: sl(),
        loadCountries: sl(),
      ),
    )
    ..registerFactory<LinkAccountCubit>(
      () => LinkAccountCubit(
        getPending: sl(),
        link: sl(),
        signIn: sl(),
        discard: sl(),
        getAttempts: sl(),
        getConnectivity: sl(),
        ticker: sl(),
        now: sl<DateTime Function()>(),
      ),
    )
    ..registerFactory<LinkExistingCubit>(
      () => LinkExistingCubit(
        getPending: sl(),
        link: sl(),
        signIn: sl(),
        discard: sl(),
        getAttempts: sl(),
        getConnectivity: sl(),
        ticker: sl(),
        now: sl<DateTime Function()>(),
      ),
    )
    ..registerFactory<ChangePasswordCubit>(
      () => ChangePasswordCubit(
        changePassword: sl(),
        getAttempts: sl(),
        getConnectivity: sl(),
        ticker: sl(),
        now: sl<DateTime Function()>(),
      ),
    )
    ..registerFactory<DeleteAccountCubit>(
      () => DeleteAccountCubit(
        deleteAccount: sl(),
        getMethods: sl(),
        getAttempts: sl(),
        getConnectivity: sl(),
        ticker: sl(),
        now: sl<DateTime Function()>(),
      ),
    )
    ..registerFactory<SignUpCubit>(
      () => SignUpCubit(
        createAccount: sl(),
        getConnectivity: sl(),
        loadCountries: sl(),
      ),
    )
    // The flow's mode and the email it starts with:
    // `sl<PasswordRecoveryBloc>(param1: mode, param2: email)`.
    ..registerFactoryParam<PasswordRecoveryBloc, RecoveryMode, String?>(
      (mode, email) => PasswordRecoveryBloc(
        mode: mode,
        email: email,
        requestCode: sl(),
        verifyCode: sl(),
        resetPassword: sl(),
        getConnectivity: sl(),
        ticker: sl(),
        now: sl<DateTime Function()>(),
      ),
    );

  // It drops the pending sign-in on sign-out and expiry. Core registers the
  // cleaner; a bare locator in a test may have none.
  if (sl.isRegistered<UserDataCleaner>()) {
    sl<UserDataCleaner>().register(sl<SocialSignInSession>());
  }
}
