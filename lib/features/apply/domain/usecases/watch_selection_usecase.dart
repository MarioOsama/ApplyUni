import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';

/// The selection now and after every change, null when there is none (spec
/// 006, research R4): what the bar, the sheet and Pick universities show.
class WatchSelectionUseCase implements StreamUseCase<Selection?, NoParams> {
  /// Creates the use case.
  WatchSelectionUseCase(this._selection);

  final SelectionRepository _selection;

  /// The selection now, or null: for a route that needs one to open.
  Selection? get current => _selection.current;

  @override
  Stream<Selection?> call(NoParams params) => _selection.watch();
}
