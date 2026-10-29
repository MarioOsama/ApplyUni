import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/success_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Password updated (A.9): the reset worked and the student is signed in.
///
/// It reads [PasswordRecoveryBloc] from the flow's route, which also wraps
/// it in the step guard. Continue, and system back, hand the session to
/// `AuthBloc`; the guard then opens the screen the student came from, or
/// Explore, and the reset screens leave the history (FR-018).
class PasswordResetSuccessPage extends StatefulWidget {
  /// Creates the page.
  const PasswordResetSuccessPage({super.key});

  @override
  State<PasswordResetSuccessPage> createState() =>
      _PasswordResetSuccessPageState();
}

class _PasswordResetSuccessPageState extends State<PasswordResetSuccessPage> {
  late final PasswordRecoveryBloc _bloc;

  // Read once: Continue drops the flow's state while the guard is still
  // leaving this screen.
  late final String? _email;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<PasswordRecoveryBloc>();
    _email = _bloc.state.session?.student.email;
  }

  void _continue() =>
      _bloc.add(const PasswordRecoveryEvent.continueRequested());

  void _onContinued(BuildContext context, PasswordRecoveryState state) {
    final session = state.session;
    if (session == null) return;
    // The session is read before FlowExited drops it.
    _bloc.add(const PasswordRecoveryEvent.flowExited());
    context.read<AuthBloc>().add(AuthEvent.signedIn(session));
  }

  @override
  Widget build(BuildContext context) {
    final email = _email;
    // Only for the frame before the guard sends a cold link to A.6.
    if (email == null) return const ColoredBox(color: AppColors.white);

    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    return BlocListener<PasswordRecoveryBloc, PasswordRecoveryState>(
      listenWhen: (previous, current) =>
          previous.exit != RecoveryExit.continued &&
          current.exit == RecoveryExit.continued,
      listener: _onContinued,
      child: PopScope(
        // The steps behind are done; back means Continue (FR-018).
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _continue();
        },
        child: AppScaffold(
          background: AppColors.white,
          actionBar: AppActionBar.primary(
            label: l10n.passwordUpdatedContinue,
            onPressed: _continue,
          ),
          body: Padding(
            // As Account created (A.4): 56 under the status bar, inset 24,
            // the scaffold's 20 plus 4.
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.s4,
              end: AppSpacing.s4,
              top: AppSpacing.s24 + AppSpacing.s24 + AppSpacing.s8,
              bottom: AppSpacing.sectionGap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s16,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SuccessBubble(icon: AppIcons.keyRound),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s6,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.passwordUpdatedTitle,
                        style: text.hero.copyWith(color: colors.textPrimary),
                      ),
                    ),
                    Text(
                      l10n.passwordUpdatedBody,
                      style: text.body.copyWith(color: AppColors.navy),
                    ),
                  ],
                ),
                Row(
                  spacing: AppSpacing.s8,
                  children: [
                    Icon(
                      AppIcons.mail,
                      size: AppIconSizes.inlineSmall,
                      color: AppColors.navy,
                    ),
                    Expanded(
                      child: Text(
                        l10n.passwordUpdatedSignedInAs(ltr(email)),
                        style: text.bodyNote.copyWith(color: AppColors.navy),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
