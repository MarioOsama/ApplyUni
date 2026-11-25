import 'package:apply_uni_app/features/applications/domain/repositories/applications_repository.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/watch_applications_changes_usecase.dart';
import 'package:mocktail/mocktail.dart';

/// A mocked [ApplicationsRepository], for the use case tests.
class MockApplicationsRepository extends Mock
    implements ApplicationsRepository {}

/// A mocked [GetApplicationsUseCase], for `ApplicationsCubit`'s tests.
class MockGetApplicationsUseCase extends Mock
    implements GetApplicationsUseCase {}

/// A mocked [WatchApplicationsChangesUseCase], for `ApplicationsCubit`'s
/// tests.
class MockWatchApplicationsChangesUseCase extends Mock
    implements WatchApplicationsChangesUseCase {}

/// A mocked [GetApplicationLabelsUseCase], for `ApplicationsCubit`'s tests.
class MockGetApplicationLabelsUseCase extends Mock
    implements GetApplicationLabelsUseCase {}

/// A mocked [GetApplicationUseCase], for `ApplicationDetailsCubit`'s tests.
class MockGetApplicationUseCase extends Mock implements GetApplicationUseCase {}

/// A mocked [GetUniversityRowsUseCase], for `ApplicationDetailsCubit`'s
/// tests.
class MockGetUniversityRowsUseCase extends Mock
    implements GetUniversityRowsUseCase {}
