import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Keeps a later reset step from opening without the earlier ones (FR-028,
/// contracts/recovery-routing.md §2).
///
/// go_router's redirects can't see the flow's bloc, which the shell route
/// creates, so the step checks it itself: the code step needs the email a
/// code went to, the new-password step an accepted code, and the done step
/// a session. Without it, [onMissing] sends the student to the flow's
/// first step, after the frame, since go_router can't navigate during a
/// build, and nothing shows meanwhile. A cold link gets a fresh, empty
/// bloc and lands there too.
///
/// It checks once, when the step opens. Later the flow itself clears what
/// the step needed, such as a code the reset refused, and moves the
/// student on its own; checking again would send them to step 1 instead.
class RecoveryStepGuard extends StatefulWidget {
  /// Guards [child], the page of [step].
  const RecoveryStepGuard({
    required this.step,
    required this.onMissing,
    required this.child,
    super.key,
  });

  /// The step [child] shows.
  final RecoveryStep step;

  /// Goes to the flow's first step.
  final VoidCallback onMissing;

  /// The step's page.
  final Widget child;

  /// Whether [state] holds what [step] needs.
  static bool isReady(RecoveryStep step, PasswordRecoveryState state) =>
      switch (step) {
        RecoveryStep.email => true,
        RecoveryStep.code => state.requestedEmail != null,
        RecoveryStep.newPassword => state.acceptedCode != null,
        RecoveryStep.done => state.session != null,
      };

  @override
  State<RecoveryStepGuard> createState() => _RecoveryStepGuardState();
}

class _RecoveryStepGuardState extends State<RecoveryStepGuard> {
  late final bool _ready = RecoveryStepGuard.isReady(
    widget.step,
    context.read<PasswordRecoveryBloc>().state,
  );

  @override
  void initState() {
    super.initState();
    if (!_ready) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onMissing();
      });
    }
  }

  @override
  Widget build(BuildContext context) => _ready
      ? widget.child
      // A blank page for the one frame before the move.
      : const ColoredBox(color: AppColors.white, child: SizedBox.expand());
}
