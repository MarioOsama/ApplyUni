import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [ShouldShowPrePromptUseCase] needs to know: who is looking.
class ShouldShowPrePromptParams extends Equatable {
  /// Creates the params; [signedIn] is whether a student (not a guest) is
  /// signed in.
  const ShouldShowPrePromptParams({required this.signedIn});

  /// Whether a student is signed in.
  final bool signedIn;

  @override
  List<Object?> get props => [signedIn];
}

/// Whether the pre-prompt (N.6) is due (spec 008 US4, FR-017, FR-018): a
/// student is signed in, the sheet has not been shown on this installation,
/// and notifications are not already allowed (a phone that allows them
/// without asking, such as an older Android, reports granted).
///
/// It does not know where the student is: the screen that opens the sheet
/// decides that (N.6 never opens over another screen). The permission is
/// read last, so a guest or a student who has seen the sheet costs no call to
/// the phone. It never fails.
class ShouldShowPrePromptUseCase
    implements UseCase<bool, ShouldShowPrePromptParams> {
  /// Creates the use case.
  const ShouldShowPrePromptUseCase(this._push);

  final PushRepository _push;

  @override
  Future<Either<Failure, bool>> call(ShouldShowPrePromptParams params) async {
    if (!params.signedIn) return const Right(false);
    if (await _push.isPrePromptShown()) return const Right(false);
    final status = await _push.status();
    return Right(status != NotificationPermission.granted);
  }
}
