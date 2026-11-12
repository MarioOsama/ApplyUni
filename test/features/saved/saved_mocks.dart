import 'package:apply_uni_app/features/saved/data/datasources/saved_remote_data_source.dart';
import 'package:apply_uni_app/features/saved/domain/repositories/saved_repository.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/remove_saved_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/watch_saved_usecase.dart';
import 'package:mocktail/mocktail.dart';

/// Mocks of the saved feature's contracts and use cases (spec 006).
class MockSavedRepository extends Mock implements SavedRepository {}

/// See [SavedRemoteDataSource].
class MockSavedRemoteDataSource extends Mock implements SavedRemoteDataSource {}

/// See [LoadSavedUseCase].
class MockLoadSavedUseCase extends Mock implements LoadSavedUseCase {}

/// See [WatchSavedUseCase].
class MockWatchSavedUseCase extends Mock implements WatchSavedUseCase {}

/// See [SaveProgrammeUseCase].
class MockSaveProgrammeUseCase extends Mock implements SaveProgrammeUseCase {}

/// See [RemoveSavedProgrammeUseCase].
class MockRemoveSavedProgrammeUseCase extends Mock
    implements RemoveSavedProgrammeUseCase {}
