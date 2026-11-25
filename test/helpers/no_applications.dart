import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../features/applications/applications_mocks.dart';
import 'mocks.dart';

/// Registers an [ApplicationsCubit] factory in [locator] (the app's `sl` by
/// default) over a list of [applications] (empty by default) that never asks
/// the server, so the Applications tab (spec 007, US1) builds and shows MA.3,
/// or the cards given.
///
/// For tests that open the Applications tab as a signed-in student but check
/// something else. The tab is tested under `test/features/applications/` and
/// `tab_root_page_test.dart`. Nothing is registered when an
/// [ApplicationsCubit] already is. Undo it with [unregisterNoApplications].
void registerNoApplications([
  GetIt? locator,
  List<ApplicationSummary> applications = const [],
]) {
  final l = locator ?? sl;
  if (l.isRegistered<ApplicationsCubit>()) return;
  l.registerFactory<ApplicationsCubit>(() => noApplicationsCubit(applications));
}

/// An [ApplicationsCubit] over [applications] (empty by default) that never
/// asks the server: for a test that provides the cubit itself.
ApplicationsCubit noApplicationsCubit([
  List<ApplicationSummary> applications = const [],
]) {
  registerFallbackValue(const NoParams());
  registerFallbackValue(const GetApplicationsParams());
  registerFallbackValue(const GetApplicationLabelsParams(departmentId: 1));
  final get = MockGetApplicationsUseCase();
  when(() => get(any())).thenAnswer((_) async => Right(applications));
  final watch = MockWatchApplicationsChangesUseCase();
  when(() => watch(any())).thenAnswer((_) => const Stream.empty());
  final labels = MockGetApplicationLabelsUseCase();
  when(() => labels(any())).thenAnswer(
    (_) async => const Right(ApplicationLabels.none),
  );
  final connectivity = MockGetConnectivityStatusUseCase();
  when(
    () => connectivity(any()),
  ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
  return ApplicationsCubit(
    getApplications: get,
    watchChanges: watch,
    getLabels: labels,
    getConnectivity: connectivity,
  );
}

/// Removes what [registerNoApplications] registered, if it is there.
Future<void> unregisterNoApplications([GetIt? locator]) async {
  final l = locator ?? sl;
  if (l.isRegistered<ApplicationsCubit>()) {
    await l.unregister<ApplicationsCubit>();
  }
}
