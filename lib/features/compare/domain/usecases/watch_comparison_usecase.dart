import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';

/// The comparison now and after every change: what the compare button and
/// the Compare page show.
class WatchComparisonUseCase implements StreamUseCase<Comparison, NoParams> {
  /// Creates the use case.
  const WatchComparisonUseCase(this._repository);

  final ComparisonRepository _repository;

  /// The comparison now: for the first frame, before the stream says
  /// anything.
  Comparison get current => _repository.current;

  @override
  Stream<Comparison> call(NoParams params) => _repository.watch();
}
