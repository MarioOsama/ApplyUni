import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Records that the pre-prompt (N.6) has been shown on this installation, so
/// it never comes back (spec 008 US4, FR-019). It never fails: a flag that
/// can't be saved is logged by the repository and the sheet may show once
/// more.
class MarkPrePromptShownUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const MarkPrePromptShownUseCase(this._push);

  final PushRepository _push;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _push.markPrePromptShown();
    return const Right(unit);
  }
}
