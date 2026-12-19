import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../features/saved/saved_mocks.dart';

/// Registers a [HeartCubit] factory and a [SavedCubit] factory in
/// [locator] (the app's `sl` by default) over a loaded Saved list of
/// [programmes] (empty by default) that never asks the server, so P.1's
/// heart and the Saved tab (spec 006, US7) build and do nothing.
///
/// For tests that open P.1 or the Saved tab as a signed-in student but
/// check something else. The heart and the tab are tested under
/// `test/features/saved/` and `tab_root_page_test.dart`. Nothing is
/// registered when a [HeartCubit] already is. Undo it with
/// [unregisterNoSaved].
void registerNoSaved([
  GetIt? locator,
  List<SavedProgramme> programmes = const [],
]) {
  final l = locator ?? sl;
  if (l.isRegistered<HeartCubit>()) return;
  registerFallbackValue(const NoParams());
  registerFallbackValue(const LoadSavedParams());
  MockWatchSavedUseCase watchOf() {
    final watch = MockWatchSavedUseCase();
    when(() => watch.current).thenReturn(SavedLoaded(programmes));
    when(() => watch(any())).thenAnswer((_) => const Stream.empty());
    return watch;
  }

  MockLoadSavedUseCase loadOf() {
    final load = MockLoadSavedUseCase();
    when(() => load(any())).thenAnswer((_) async => Right(programmes));
    return load;
  }

  l
    ..registerFactoryParam<HeartCubit, int, void>(
      (programmeId, _) => HeartCubit(
        programmeId: programmeId,
        loadSaved: loadOf(),
        watchSaved: watchOf(),
        saveProgramme: MockSaveProgrammeUseCase(),
        removeSaved: MockRemoveSavedProgrammeUseCase(),
      ),
    )
    ..registerFactory<SavedCubit>(
      () => SavedCubit(
        watchSaved: watchOf(),
        loadSaved: loadOf(),
        saveProgramme: MockSaveProgrammeUseCase(),
        removeSavedProgramme: MockRemoveSavedProgrammeUseCase(),
      ),
    );
}

/// Removes what [registerNoSaved] registered, if it is there.
Future<void> unregisterNoSaved([GetIt? locator]) async {
  final l = locator ?? sl;
  if (l.isRegistered<HeartCubit>()) await l.unregister<HeartCubit>();
  if (l.isRegistered<SavedCubit>()) await l.unregister<SavedCubit>();
}
