import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_fill_scroll.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/new_password_fields.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/recovery_error_message.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/recovery_submit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// New password (A.8), step 3 of 3: the new password twice, then "Save and
/// sign in".
///
/// It reads [PasswordRecoveryBloc] from the flow's route, which also wraps
/// it in the step guard. A reset that worked lets the system offer to save
/// the new password (spec edge case "Autofill"). Navigation is passed in by
/// the route, as on the other steps.
class ResetPasswordPage extends StatefulWidget {
  /// Creates the page.
  const ResetPasswordPage({
    required this.onDone,
    required this.onCodeRejected,
    required this.onBack,
    required this.onSignIn,
    super.key,
  });

  /// Opens A.9, once the reset signed the student in.
  final VoidCallback onDone;

  /// Returns to A.7, once the reset refused the code (FR-014).
  final VoidCallback onCodeRejected;

  /// Goes back to A.7, from the back control.
  final VoidCallback onBack;

  /// Opens Sign in, once the reset worked but its sign-in failed and
  /// `AuthBloc` holds the email and the note (FR-019).
  final VoidCallback onSignIn;

  /// The steps of the reset flow, for the header's "3 / 3".
  static const int steps = 3;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage>
    with WidgetsBindingObserver {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmation = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmationFocus = FocusNode();
  // The whole fields, labels included; a focus node's context is only the
  // input.
  final GlobalKey _passwordKey = GlobalKey();
  final GlobalKey _confirmationKey = GlobalKey();
  final GlobalKey _submitKey = GlobalKey();

  // Kept from initState, as on A.6: the focus and pop callbacks also run
  // while the page is torn down.
  late final PasswordRecoveryBloc _bloc;

  // Set once AuthBloc is told the sign-in failed, until it holds the note.
  bool _awaitingSignIn = false;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<PasswordRecoveryBloc>();
    _passwordFocus.addListener(
      () => _onFocusChanged(_passwordFocus, RecoveryField.newPassword),
    );
    _confirmationFocus.addListener(
      () => _onFocusChanged(_confirmationFocus, RecoveryField.confirmation),
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _password.dispose();
    _confirmation.dispose();
    _passwordFocus.dispose();
    _confirmationFocus.dispose();
    super.dispose();
  }

  void _onFocusChanged(FocusNode node, RecoveryField field) {
    if (node.hasFocus) {
      _reveal();
    } else if (!_bloc.isClosed) {
      _bloc.add(PasswordRecoveryEvent.fieldLeft(field));
    }
  }

  // The keyboard opening shrinks the page; keep the button in view too.
  @override
  void didChangeMetrics() => _reveal();

  /// Keeps the focused field and the button above the keyboard (FR-035).
  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final (node, key) = _passwordFocus.hasFocus
          ? (_passwordFocus, _passwordKey)
          : (_confirmationFocus, _confirmationKey);
      final action = _submitKey.currentContext;
      final field = key.currentContext;
      final input = node.context;
      if (!node.hasFocus || action == null || field == null) return;
      if (input == null) return;
      revealAboveKeyboard(action: action, field: field, input: input);
    });
  }

  void _submit() {
    _bloc.add(const PasswordRecoveryEvent.newPasswordSubmitted());
    // The bloc marks both fields touched first; send the student to the
    // first one to fix, or close the keyboard while the reset runs.
    final state = _bloc.state;
    if (!state.newPassword.isValid) {
      _passwordFocus.requestFocus();
    } else if (!state.confirmation.isValid) {
      _confirmationFocus.requestFocus();
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  void _back() {
    // Ignored while a request runs, like system back (FR-033). The pop
    // callback tells the bloc, as for system back: telling it here too
    // would arrive twice before the bloc moves, and take it back two steps.
    if (_bloc.state.isBusy) return;
    widget.onBack();
  }

  void _onState(BuildContext context, PasswordRecoveryState state) {
    switch (state) {
      case PasswordRecoveryState(step: RecoveryStep.done):
        // The system offers to save the new password (spec edge case).
        TextInput.finishAutofillContext();
        widget.onDone();
      case PasswordRecoveryState(step: RecoveryStep.code):
        widget.onCodeRejected();
      case PasswordRecoveryState(
        exit: RecoveryExit.signInFailed,
        :final requestedEmail?,
      ):
        TextInput.finishAutofillContext();
        // The email is read before FlowExited drops it.
        _bloc.add(const PasswordRecoveryEvent.flowExited());
        final auth = context.read<AuthBloc>();
        _awaitingSignIn = true;
        auth.add(AuthEvent.passwordResetButSignInFailed(requestedEmail));
        _openSignInWhenReady(auth.state);
      case PasswordRecoveryState(error: RecoveryError.passwordRejected):
        _passwordFocus.requestFocus();
      case _:
        break;
    }
  }

  // Sign in reads the email and the note from AuthBloc, which handles the
  // event asynchronously: open it only once the bloc holds them.
  void _openSignInWhenReady(AuthState auth) {
    if (!_awaitingSignIn || !mounted) return;
    if (auth case Unauthenticated(reason: UnauthReason.passwordReset)) {
      _awaitingSignIn = false;
      widget.onSignIn();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<AuthBloc, AuthState>(
      listener: (_, auth) => _openSignInWhenReady(auth),
      child: BlocConsumer<PasswordRecoveryBloc, PasswordRecoveryState>(
        listenWhen: (previous, current) =>
            previous.step == RecoveryStep.newPassword &&
            // On to A.9, or back to A.7 with the code's message: back
            // itself carries no message and pops on its own.
            (current.step == RecoveryStep.done ||
                (current.step == RecoveryStep.code && current.error != null) ||
                (previous.exit == null && current.exit != null) ||
                (previous.error != current.error &&
                    current.error == RecoveryError.passwordRejected)),
        listener: _onState,
        builder: (context, state) => PopScope(
          // Leaving mid-request would drop the reset's outcome (FR-033).
          canPop: !state.isBusy,
          // System back and the swipe pop without the back control. Only
          // from this step: a page removed as the flow ends must not move
          // the bloc.
          onPopInvokedWithResult: (didPop, _) {
            if (didPop &&
                !_bloc.isClosed &&
                _bloc.state.step == RecoveryStep.newPassword) {
              _bloc.add(const PasswordRecoveryEvent.backRequested());
            }
          },
          child: AppScaffold(
            background: AppColors.white,
            navBar: AuthTopBar.back(
              onBack: _back,
              step: 3,
              total: ResetPasswordPage.steps,
            ),
            top: const OfflineBanner(),
            scrollable: false,
            body: AuthFillScroll(
              // The auth screens inset 24: the scaffold's 20 plus 4 (A.8).
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.s4,
                end: AppSpacing.s4,
                top: AppSpacing.s24 + AppSpacing.s4,
                bottom: AppSpacing.sectionGap,
              ),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s18,
                  children: [
                    // No line under the title: the checklist says what a
                    // password needs (Maro, 2026-10-29).
                    AuthTitle(title: l10n.resetNewPasswordTitle),
                    NewPasswordFields(
                      password: state.newPassword.value,
                      passwordsMatch: state.passwordsMatch,
                      passwordController: _password,
                      confirmationController: _confirmation,
                      passwordFocus: _passwordFocus,
                      confirmationFocus: _confirmationFocus,
                      passwordKey: _passwordKey,
                      confirmationKey: _confirmationKey,
                      passwordError:
                          state.error == RecoveryError.passwordRejected
                          ? recoveryErrorMessage(
                              RecoveryError.passwordRejected,
                              l10n,
                            )
                          : NewPasswordFields.passwordMessage(
                              state.newPasswordError,
                              l10n,
                            ),
                      confirmationError: NewPasswordFields.confirmationMessage(
                        state.confirmationError,
                        l10n,
                      ),
                      onPasswordChanged: (value) => _bloc.add(
                        PasswordRecoveryEvent.newPasswordChanged(value),
                      ),
                      onConfirmationChanged: (value) => _bloc.add(
                        PasswordRecoveryEvent.confirmationChanged(value),
                      ),
                      onSubmit: _submit,
                    ),
                    RecoverySubmit(
                      key: _submitKey,
                      label: l10n.resetSaveAndSignIn,
                      isLoading: state.isBusy,
                      onSubmit: _submit,
                      error: switch (state.error) {
                        // Shown under the field instead.
                        RecoveryError.passwordRejected || null => null,
                        final error => recoveryErrorMessage(error, l10n),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
