import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/add_to_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers a [CompareButtonCubit] factory in [locator] (the app's `sl` by
/// default) over a store of its own with nothing in the comparison, so P.1's
/// compare button (spec 006, US8) builds and shows as empty.
///
/// For tests that open a catalogue page but check something else: every
/// page is wrapped in `CatalogueSlotBuilders.wrap`, which reads the cubit
/// when P.1's hero is built. The button is tested under
/// `test/features/compare/`. Nothing is registered when a
/// [CompareButtonCubit] already is. Undo it with [unregisterNoCompare].
void registerNoCompare([GetIt? locator]) {
  final l = locator ?? sl;
  if (l.isRegistered<CompareButtonCubit>()) return;
  l.registerFactory<CompareButtonCubit>(noCompareCubit);
}

/// A [CompareButtonCubit] over a comparison of its own, which is empty.
CompareButtonCubit noCompareCubit() {
  final repository = ComparisonRepositoryImpl(ComparisonStore());
  return CompareButtonCubit(
    addToComparison: AddToComparisonUseCase(repository),
    removeFromComparison: RemoveFromComparisonUseCase(repository),
    watchComparison: WatchComparisonUseCase(repository),
  );
}

/// Removes what [registerNoCompare] registered, if it is there.
Future<void> unregisterNoCompare([GetIt? locator]) async {
  final l = locator ?? sl;
  if (l.isRegistered<CompareButtonCubit>()) {
    await l.unregister<CompareButtonCubit>();
  }
}
