import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/repositories/saved_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [LoadSavedUseCase] is asked.
class LoadSavedParams extends Equatable {
  /// Creates the params; [refresh] asks the server again.
  const LoadSavedParams({this.refresh = false});

  /// Whether to ask the server even when the list is loaded (pull to
  /// refresh).
  final bool refresh;

  @override
  List<Object?> get props => [refresh];
}

/// Loads the student's Saved list into the shared state (spec 006, research
/// R9).
///
/// No connectivity check first, unlike the writes: a loaded list is answered
/// from memory (it must work offline), and an offline request fails with
/// `NetworkFailure` by itself, leaving the state to say so.
class LoadSavedUseCase
    implements UseCase<List<SavedProgramme>, LoadSavedParams> {
  /// Creates the use case.
  const LoadSavedUseCase(this._repository);

  final SavedRepository _repository;

  @override
  Future<Either<Failure, List<SavedProgramme>>> call(LoadSavedParams params) =>
      _repository.load(refresh: params.refresh);
}
