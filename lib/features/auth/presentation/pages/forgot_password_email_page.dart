import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/focus_listener.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_fill_scroll.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_switch_line.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/recovery_error_message.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/recovery_submit.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reset email (A.6), step 1 of 3: the email to send a code to.
///
/// It reads [PasswordRecoveryBloc] from the flow's route. Whether or not
/// the email has an account, a sent code leads to the code step with the
/// same words (FR-003, SC-002). Navigation is passed in by the route, as
/// on Sign in.
///
/// For the signed-in student's own account (from Change password, FR-027)
/// the email is the account's: shown, but not editable. An account without
/// an email types one.
class ForgotPasswordEmailPage extends StatefulWidget {
  /// Creates the page.
  const ForgotPasswordEmailPage({
    required this.onCodeRequested,
    required this.onBack,
    this.onSignIn,
    super.key,
  });

  /// Opens the code step, once a code was sent or the live one still
  /// stands (FR-010).
  final VoidCallback onCodeRequested;

  /// Leaves the flow from the back control.
  final VoidCallback onBack;

  /// "Remembered it? Sign in"; null hides the line, as for the student's
  /// own account, who is signed in.
  final VoidCallback? onSignIn;

  /// The steps of the reset flow, for the header's "1 / 3".
  static const int steps = 3;

  @override
  State<ForgotPasswordEmailPage> createState() =>
      _ForgotPasswordEmailPageState();
}

class _ForgotPasswordEmailPageState extends State<ForgotPasswordEmailPage>
    with WidgetsBindingObserver {
  late final TextEditingController _email;
  final FocusNode _emailFocus = FocusNode();
  final GlobalKey _submitKey = GlobalKey();
  // The whole field, label included; the focus node's context is only the
  // input.
  final GlobalKey _emailKey = GlobalKey();

  // Kept from initState: the focus listener also runs while the page is
  // torn down, when the context can no longer look it up.
  late final PasswordRecoveryBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<PasswordRecoveryBloc>();
    // The bloc starts with the email Sign in had, so it is here.
    _email = TextEditingController(text: _bloc.state.email.value);
    _emailFocus.addFocusListener(
      onFocused: _revealSubmit,
      onLeft: () {
        // Leaving the flow closes the bloc as the page goes.
        if (!_bloc.isClosed) {
          _bloc.add(
            const PasswordRecoveryEvent.fieldLeft(RecoveryField.email),
          );
        }
      },
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _email.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  // The keyboard opening shrinks the page; keep the button in view too.
  @override
  void didChangeMetrics() => _revealSubmit();

  /// Keeps the button and the field above the keyboard while the field has
  /// focus (FR-035).
  void _revealSubmit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_emailFocus.hasFocus) return;
      final action = _submitKey.currentContext;
      final field = _emailKey.currentContext;
      final input = _emailFocus.context;
      if (action == null || field == null || input == null) return;
      revealAboveKeyboard(action: action, field: field, input: input);
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _bloc.add(const PasswordRecoveryEvent.emailSubmitted());
  }

  // Leaving is ignored while a request runs, like system back.
  void _unlessBusy(VoidCallback action) {
    if (!_bloc.state.isBusy) action();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onSignIn = widget.onSignIn;
    return BlocConsumer<PasswordRecoveryBloc, PasswordRecoveryState>(
      // Only the move from this step to the next: the page stays below the
      // code step and must not push it again.
      listenWhen: (previous, current) =>
          previous.step == RecoveryStep.email &&
          current.step == RecoveryStep.code,
      listener: (_, _) => widget.onCodeRequested(),
      builder: (context, state) => PopScope(
        // Leaving mid-request would drop a code the server is sending.
        canPop: !state.isBusy,
        child: AppScaffold(
          background: AppColors.white,
          navBar: AuthTopBar.back(
            onBack: () => _unlessBusy(widget.onBack),
            step: 1,
            total: ForgotPasswordEmailPage.steps,
          ),
          top: const OfflineBanner(),
          scrollable: false,
          body: AuthFillScroll(
            // The auth screens inset 24: the scaffold's 20 plus 4 (A.6).
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.s4,
              end: AppSpacing.s4,
              top: AppSpacing.s24 + AppSpacing.s4,
              bottom: AppSpacing.sectionGap,
            ),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s14,
                children: [
                  AuthTitle(
                    title: l10n.forgotPasswordTitle,
                    subtitle: l10n.resetEmailBody,
                  ),
                  AppTextField(
                    key: _emailKey,
                    label: l10n.authEmailLabel,
                    hint: l10n.authEmailHint,
                    controller: _email,
                    focusNode: _emailFocus,
                    // The account's own email can't be changed (FR-027).
                    enabled: !state.emailFixed,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.email],
                    errorText: _emailMessage(state.emailError, l10n),
                    onChanged: (value) => _bloc.add(
                      PasswordRecoveryEvent.emailChanged(value),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                  RecoverySubmit(
                    key: _submitKey,
                    label: l10n.resetSendCode,
                    isLoading: state.isBusy,
                    onSubmit: _submit,
                    error: switch (state.error) {
                      final error? => recoveryErrorMessage(error, l10n),
                      null => null,
                    },
                    busyHint: l10n.resetSendingHint,
                  ),
                  // At the bottom of the screen when the form fits (A.6).
                  const Spacer(),
                  if (onSignIn != null)
                    AuthSwitchLine(
                      prompt: l10n.resetRememberedIt,
                      linkLabel: l10n.resetSignInLink,
                      onTap: () => _unlessBusy(onSignIn),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String? _emailMessage(EmailInputError? error, AppLocalizations l10n) =>
      switch (error) {
        null => null,
        EmailInputError.empty => l10n.errorEmailEmpty,
        EmailInputError.invalid => l10n.errorEmailInvalid,
        EmailInputError.tooLong => l10n.errorEmailTooLong,
      };
}
