import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/otp_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_fill_scroll.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/code_step_messages.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/resend_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reset code (A.7), step 2 of 3: the emailed code.
///
/// The sixth digit checks the code; there is no button (FR-007). It reads
/// [PasswordRecoveryBloc] from the flow's route, which also wraps it in
/// the step guard. Every way back to A.6 (the back control, system back,
/// the swipe) tells the bloc, so A.6's "Send code" opens this step again.
class VerifyOtpPage extends StatefulWidget {
  /// Creates the page.
  const VerifyOtpPage({
    required this.onCodeAccepted,
    required this.onBack,
    super.key,
  });

  /// Opens the new-password step.
  final VoidCallback onCodeAccepted;

  /// Goes back to A.6, from the back control.
  final VoidCallback onBack;

  /// The steps of the reset flow, for the header's "2 / 3".
  static const int steps = 3;

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage>
    with WidgetsBindingObserver {
  final FocusNode _codeFocus = FocusNode();
  final GlobalKey _codeKey = GlobalKey();
  final GlobalKey _resendKey = GlobalKey();

  // Kept from initState, as on A.6: the pop callback also runs while the
  // page is torn down.
  late final PasswordRecoveryBloc _bloc;

  // Whether the request running is a resend, not a check: only a check
  // shows "Checking the code…".
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<PasswordRecoveryBloc>();
    _codeFocus.addListener(_revealCode);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _codeFocus.dispose();
    super.dispose();
  }

  // The keyboard opening shrinks the page; keep the boxes in view.
  @override
  void didChangeMetrics() => _revealCode();

  /// Keeps the boxes and the resend line above the keyboard (FR-035).
  void _revealCode() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_codeFocus.hasFocus) return;
      final resend = _resendKey.currentContext;
      final code = _codeKey.currentContext;
      if (resend == null || code == null) return;
      revealAboveKeyboard(action: resend, field: code, input: code);
    });
  }

  // The boxes are locked while a request runs, which takes their focus;
  // it comes back to the first empty box once the answer is in (FR-008).
  void _refocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _codeFocus.requestFocus();
    });
  }

  void _back() {
    // Ignored while a request runs, like system back (FR-033).
    if (_bloc.state.isBusy) return;
    _bloc.add(const PasswordRecoveryEvent.backRequested());
    widget.onBack();
  }

  void _resend() {
    setState(() => _resending = true);
    _bloc.add(const PasswordRecoveryEvent.resendRequested());
  }

  void _onState(BuildContext context, PasswordRecoveryState state) {
    if (state.step == RecoveryStep.newPassword) {
      widget.onCodeAccepted();
      return;
    }
    // A request ended, or never started (offline).
    if (!state.isBusy) {
      if (_resending) setState(() => _resending = false);
      _refocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<PasswordRecoveryBloc, PasswordRecoveryState>(
      listenWhen: (previous, current) =>
          // The move to the next step, or a request starting or ending.
          (previous.step == RecoveryStep.code &&
              current.step == RecoveryStep.newPassword) ||
          (current.step == RecoveryStep.code &&
              previous.status != current.status),
      listener: _onState,
      builder: (context, state) {
        final email = ltr(state.requestedEmail ?? '');
        final checking = state.isBusy && !_resending;
        return PopScope(
          canPop: !state.isBusy,
          // System back and the swipe pop without the back control. Only
          // from this step: a page removed as the flow ends must not move
          // the bloc.
          onPopInvokedWithResult: (didPop, _) {
            if (didPop &&
                !_bloc.isClosed &&
                _bloc.state.step == RecoveryStep.code) {
              _bloc.add(const PasswordRecoveryEvent.backRequested());
            }
          },
          child: AppScaffold(
            background: AppColors.white,
            navBar: AuthTopBar.back(
              onBack: _back,
              step: 2,
              total: VerifyOtpPage.steps,
            ),
            top: const OfflineBanner(),
            scrollable: false,
            body: AuthFillScroll(
              // The auth screens inset 24: the scaffold's 20 plus 4 (A.7).
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.s4,
                end: AppSpacing.s4,
                top: AppSpacing.s24 + AppSpacing.s4,
                bottom: AppSpacing.sectionGap,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s18,
                children: [
                  AuthTitle(
                    title: l10n.resetCodeTitle,
                    subtitle: l10n.resetCodeSentTo(email),
                    emphasis: email,
                  ),
                  AppOtpField(
                    key: _codeKey,
                    length: OtpInput.length,
                    value: state.code.value,
                    focusNode: _codeFocus,
                    enabled: !state.isBusy,
                    hasError: CodeStepMessages.codeRefused.contains(
                      state.error,
                    ),
                    semanticLabel: l10n.otpFieldLabel,
                    onChanged: (code) =>
                        _bloc.add(PasswordRecoveryEvent.codeChanged(code)),
                  ),
                  Column(
                    key: _resendKey,
                    children: [
                      if (checking)
                        _Checking(label: l10n.resetCodeChecking)
                      else
                        Text(
                          l10n.resetCodeSpamHint,
                          textAlign: TextAlign.center,
                          style: context.appText.bodyNote.copyWith(
                            color: AppColors.navy,
                          ),
                        ),
                      ResendLine(
                        remaining: state.resendRemaining,
                        isBusy: state.isBusy,
                        onResend: _resend,
                      ),
                    ],
                  ),
                  CodeStepMessages(
                    state: state,
                    onRetry: () => _bloc.add(
                      const PasswordRecoveryEvent.codeSubmitted(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "Checking the code…" with a spinner, while a check runs (FR-007).
class _Checking extends StatelessWidget {
  const _Checking({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.s8,
        children: [
          SizedBox.square(
            dimension: AppStateTokens.loadingIndicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: AppStateTokens.loadingStroke,
              color: colors.primary,
            ),
          ),
          Flexible(
            child: Text(
              label,
              style: context.appText.bodyNote.copyWith(color: AppColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
