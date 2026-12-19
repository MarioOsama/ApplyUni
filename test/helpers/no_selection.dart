import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../features/apply/apply_mocks.dart';
import 'no_compare.dart';
import 'no_unread_badge.dart';

/// Registers a [SelectionCubit] in [locator] (the app's `sl` by default)
/// over a store of its own with no selection, so the selection bar (spec
/// 006, AP.5) builds to nothing and the screens look as before it.
///
/// For tests that open Explore's shell or a catalogue page but check
/// something else. The selection itself is tested under
/// `test/features/apply/`. Nothing is registered when a [SelectionCubit]
/// already is. Undo it with [unregisterNoSelection].
///
/// It also registers the empty compare button cubit ([registerNoCompare]):
/// every page that shows the selection bar sits in the same slots, which
/// also read P.1's compare button. Explore's shell also reads the bell's
/// unread badge (spec 008), so it registers the empty one too
/// ([registerNoUnreadBadge]).
void registerNoSelection([GetIt? locator]) {
  final l = locator ?? sl;
  registerNoCompare(l);
  registerNoUnreadBadge(l);
  if (l.isRegistered<SelectionCubit>()) return;
  l.registerFactory<SelectionCubit>(() {
    final repository = SelectionRepositoryImpl(SelectionStore());
    final labels = MockGetProgrammeLabelsUseCase();
    when(labels.call).thenAnswer((_) async => ProgrammeLabels.none);
    return SelectionCubit(
      watchSelection: WatchSelectionUseCase(repository),
      removeUniversity: RemoveUniversityUseCase(repository),
      clearSelection: ClearSelectionUseCase(repository),
      getLabels: labels,
    );
  });
}

/// Removes what [registerNoSelection] registered, if it is there.
Future<void> unregisterNoSelection([GetIt? locator]) async {
  final l = locator ?? sl;
  await unregisterNoCompare(l);
  await unregisterNoUnreadBadge(l);
  if (l.isRegistered<SelectionCubit>()) await l.unregister<SelectionCubit>();
}
