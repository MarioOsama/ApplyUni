import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/repositories/saved_repository.dart';

/// The Saved list's state now and after every change (spec 006, research
/// R4): what the hearts and the Saved tab show.
class WatchSavedUseCase implements StreamUseCase<SavedState, NoParams> {
  /// Creates the use case.
  const WatchSavedUseCase(this._repository);

  final SavedRepository _repository;

  /// The state now: for the first frame, before the stream says anything.
  SavedState get current => _repository.current;

  @override
  Stream<SavedState> call(NoParams params) => _repository.watch();
}
