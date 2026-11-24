import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/compare/domain/entities/replace_outcome.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'compare_picks_state.freezed.dart';

/// How replacing the comparison with the Saved list's picks is going (F.2;
/// spec 006 US8).
@freezed
sealed class ComparePicksState with _$ComparePicksState {
  /// Nothing has been asked yet.
  const factory ComparePicksState.idle() = ComparePicksIdle;

  /// The picks are being looked up.
  const factory ComparePicksState.running() = ComparePicksRunning;

  /// The comparison now holds the picks the catalogue still has;
  /// [outcome] says how many and which ones it no longer had.
  const factory ComparePicksState.replaced(ReplaceOutcome outcome) =
      ComparePicksReplaced;

  /// A lookup failed, so the comparison is unchanged.
  const factory ComparePicksState.failed(Failure failure) = ComparePicksFailed;
}
