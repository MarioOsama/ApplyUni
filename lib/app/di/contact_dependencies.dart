import 'package:apply_uni_app/features/contact/data/datasources/contact_remote_data_source.dart';
import 'package:apply_uni_app/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:apply_uni_app/features/contact/domain/repositories/contact_repository.dart';
import 'package:apply_uni_app/features/contact/domain/usecases/send_contact_message_usecase.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_draft_store.dart';
import 'package:get_it/get_it.dart';

/// Registers the contact feature (spec 009 US7): the `ContactUs` request and
/// the form's cubit.
///
/// Runs after the network (the data source needs `ApiClient`) and auth (the
/// cubit reads the signed-in student and the countries). Like every
/// `registerXDependencies`, it takes the locator as a parameter so tests can
/// pass a fresh one. The reach-us targets (US8) don't live here: they come
/// from the settings feature.
void registerContactDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<ContactRemoteDataSource>(
      () => ContactRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ContactRepository>(
      () => ContactRepositoryImpl(
        remote: sl(),
        storage: sl(),
        logger: sl(),
      ),
    )
    ..registerLazySingleton<SendContactMessageUseCase>(
      () => SendContactMessageUseCase(sl()),
    )
    // One for the app: it carries a guest's text across the sign-in that
    // replaces the router's stack (FR-052a).
    ..registerLazySingleton<ContactDraftStore>(ContactDraftStore.new)
    ..registerFactory<ContactCubit>(
      () => ContactCubit(
        getStudent: sl(),
        sendMessage: sl(),
        loadCountries: sl(),
        getConnectivity: sl(),
        draftStore: sl(),
      ),
    );
}
