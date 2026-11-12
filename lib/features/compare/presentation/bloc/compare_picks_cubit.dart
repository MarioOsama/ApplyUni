import 'package:apply_uni_app/features/compare/domain/entities/comparison_pick.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/replace_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_picks_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'compare_picks_state.dart';

/// Runs "Compare {n} programmes" from the Saved list's pick mode (F.2;
/// spec 006 US8, T076).
///
/// The Saved feature cannot import compare, so the app layer creates this
/// cubit in the Saved tab's builder and hands the picks over: it runs the
/// replace and exposes the answer in its state, which the app layer reads
/// to show the messages and open the comparison.
class ComparePicksCubit extends Cubit<ComparePicksState> {
  /// Creates the cubit.
  ComparePicksCubit({required ReplaceComparisonUseCase replaceComparison})
    : _replaceComparison = replaceComparison,
      super(const ComparePicksState.idle());

  final ReplaceComparisonUseCase _replaceComparison;

  /// Replaces the comparison with [picks], in pick order.
  ///
  /// The state is running while the lookups go, then replaced or failed
  /// (a failure leaves the comparison as it was). A second call while one
  /// runs does nothing. Nothing is emitted once the cubit is closed, so a
  /// reader that finds the state still running knows it was cut short.
  Future<void> replace(List<ComparisonPick> picks) async {
    if (state is ComparePicksRunning) return;
    emit(const ComparePicksState.running());
    final result = await _replaceComparison(ReplaceComparisonParams(picks));
    if (isClosed) return;
    emit(
      result.fold(
        ComparePicksState.failed,
        ComparePicksState.replaced,
      ),
    );
  }
}
